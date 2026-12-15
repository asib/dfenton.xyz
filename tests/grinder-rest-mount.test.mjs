import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
import { parseDisplayMesh } from '../src/components/cad/displayMesh';
import { compileDrawings } from '../src/components/cad/drawingCompiler';
import { dimensionValue } from '../src/components/cad/drawings';
import { configuredSource, defaults, parseParameters } from '../src/components/cad/parameters';
import { binaryStl } from '../src/components/cad/stl';

const folder = new URL('../public/misc/grinder-rest-mount/', import.meta.url);
const source = readFileSync(new URL('grinder-rest-mount.scad', folder), 'utf8');
const metadata = JSON.parse(readFileSync(new URL('meta.json', folder), 'utf8'));
const schema = parseParameters(parameters(source), source);
const configured = changes => configuredSource(source, schema, { ...defaults(schema), ...changes });

const compile = (changes, check) => {
  const result = render(configured(changes));
  try { return check(result); } finally { result.free(); }
};
// The model's modules with `body` in place of the geometry it draws.
const solid = (body, changes = {}) => {
  const text = configured(changes), end = text.indexOf('\nif (drawing) {');
  expect(end).toBeGreaterThan(0);
  const result = render(`${text.slice(0, end)}\n${body}`);
  try { return { ok: result.ok, error: result.error, points: vertices(Array.from(result.positions)) }; } finally { result.free(); }
};
const vertices = positions => Array.from({ length: positions.length / 3 }, (_, i) => positions.slice(3 * i, 3 * i + 3));
const range = (points, axis) => [Math.min(...points.map(p => p[axis])), Math.max(...points.map(p => p[axis]))];
const legend = metadata.customizer.parts.map(part => ({ id: part.id, rgb: part.color.match(/\w\w/g).map(h => parseInt(h, 16)) }));
const partVertices = (result, id) => {
  const { rgb } = legend.find(part => part.id === id), positions = Array.from(result.preview_positions);
  return JSON.parse(result.groups)
    .filter(group => group.color.slice(0, 3).every((c, i) => Math.abs(Math.round(c * 255) - rgb[i]) <= 1))
    .flatMap(group => vertices(positions.slice(9 * group.start / 3, 9 * (group.start + group.count) / 3)));
};

test('saved STL and colored display match a fresh default compilation', () => {
  const saved = parseDisplayMesh(JSON.parse(readFileSync(new URL(metadata.displayModel, folder), 'utf8')));
  const result = render(source);
  try {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
    expect(Buffer.from(binaryStl(result.positions, result.normals)).equals(readFileSync(new URL(metadata.model, folder)))).toBe(true);
    expect(saved.positions).toEqual(result.preview_positions);
    expect(saved.normals).toEqual(result.preview_normals.map(value => value === 0 ? 0 : value));
    expect(saved.groups).toEqual(JSON.parse(result.groups));
  } finally { result.free(); }
});

test.each(['assembly', 'base', 'sled', 'knob', 'shoe', 'pad'])('every source color in the %s view belongs to a legend part', View => {
  compile({ View }, result => {
    expect(result.ok).toBe(true);
    for (const group of JSON.parse(result.groups)) {
      const rgb = group.color.slice(0, 3).map(c => Math.round(c * 255));
      expect(legend.some(part => part.rgb.every((c, i) => Math.abs(c - rgb[i]) <= 1))).toBe(true);
    }
  });
});

// Sizes and volumes (cm³) of the parts as they were first printed.
test.each([
  ['base', [80, 159, 13.4], 151.4],
  ['sled', [91, 104, 20.4], 126.1],
  ['knob', [38, 35.17, 20], 17.0],
  ['shoe', [18, 26, 7], 2.8],
  ['pad', [32, 32, 3], 2.3],
])('the %s prints flat on the bed, closed, at its size', (View, size, volume) => {
  compile({ View }, result => {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
    const points = vertices(Array.from(result.positions));
    size.forEach((length, axis) => {
      const [low, high] = range(points, axis);
      expect(high - low).toBeCloseTo(length, 1);
    });
    expect(range(points, 2)[0]).toBeCloseTo(0, 4);
    // Outward-facing triangles of a closed mesh enclose the part's volume, and their areas cancel.
    let enclosed = 0;
    const area = [0, 0, 0];
    for (let i = 0; i < points.length; i += 3) {
      const [a, b, c] = points.slice(i, i + 3);
      const cross = [0, 1, 2].map(k => { const [m, n] = [(k + 1) % 3, (k + 2) % 3]; return (b[m] - a[m]) * (c[n] - a[n]) - (b[n] - a[n]) * (c[m] - a[m]); });
      cross.forEach((value, k) => { area[k] += value / 2; enclosed += a[k] * value / 6; });
      // Nothing above the bed faces down more steeply than 45 degrees, except the
      // small pocket floors and the base's bolt-hole skins, which bridge.
      const length = Math.hypot(...cross), z = Math.min(a[2], b[2], c[2]);
      if (length > 1e-6 && z > 0.05 && cross[2] / length < -0.72) {
        expect(cross[2] / length).toBeLessThan(-0.999);
        expect(View).toBe('base');
        expect(Math.max(...[[a, b], [b, c], [c, a]].map(([p, q]) => Math.hypot(p[0] - q[0], p[1] - q[1])))).toBeLessThan(12);
      }
    }
    area.forEach(value => expect(value).toBeCloseTo(0, 1));
    expect(enclosed / 1000).toBeCloseTo(volume, 1);
  });
});

test('the sled rests on the two bevels and touches nothing else', () => {
  // A hair above its seat the sled clears the base; 0.1 mm below, the two overlap
  // only along the bevels, which run from 36 to 40 mm out and 9.4 to 13.4 mm up.
  const overlap = drop => solid(`intersection() { base(); translate([0, 0, sled_z - ${drop}]) sled(); }`);
  expect(overlap(-0.01).points).toEqual([]);
  const { ok, points } = overlap(0.1);
  expect(ok).toBe(true);
  expect(points.length).toBeGreaterThan(0);
  for (const [x, , z] of points) {
    expect(Math.abs(x)).toBeGreaterThan(35.8);
    expect(Math.abs(x)).toBeLessThan(40.01);
    expect(z).toBeGreaterThan(9.2);
  }
  expect(range(points, 0)[0]).toBeLessThan(-36);
  expect(range(points, 0)[1]).toBeGreaterThan(36);
});

test('a base printed 0.5 mm narrow still carries the sled on its bevels', () => {
  // The bevels move in 0.25 mm a side, so the sled sits 0.25 mm lower, with 0.05 mm left under its flat.
  const narrow = `module narrow() for (s = [-1, 1]) translate([-0.25 * s, 0, 0])
    intersection() { base(); translate([s * 50, -100, 0]) cube([100, 300, 100], center = true); }`;
  const lowered = extra => solid(`${narrow} intersection() { narrow(); translate([0, 0, sled_z - 0.25 - ${extra}]) sled(); }`).points;
  expect(lowered(-0.02)).toEqual([]);
  const points = lowered(0.04);
  expect(points.length).toBeGreaterThan(0);
  for (const [x] of points) expect(Math.abs(x)).toBeGreaterThan(35);
});

test('the shoe, the lock bolt and the rest\'s bolts clear the base along the whole travel', () => {
  const moving = `translate([0, -lock_row, channel_depth - 0.01]) { shoe(); translate([0, 0, -Shoe_floor]) mirror([0, 0, 1]) hex_bolt(Lock_bolt_length); }
    for (x = [-1, 1]) translate([x * Stud_spacing / 2, -stud_row, sled_z + head_pocket]) mirror([0, 0, 1]) hex_bolt(Stud_length);`;
  for (const at of [0, 27.5, 55]) expect(solid(`intersection() { base(); translate([0, ${-at}, 0]) { ${moving} } }`).points).toEqual([]);
  expect(solid(`intersection() { base(); translate([0, -57, 0]) { ${moving} } }`).points.length).toBeGreaterThan(0);
  // The sled passes over the bench bolts' heads, and the knob clears the rest's foot.
  expect(solid('intersection() { translate([0, 0, sled_z]) sled(); for (p = fixings) translate([p[0], p[1], base_height - head_pocket]) hex_bolt(40); }').points).toEqual([]);
  expect(solid('intersection() { translate([0, -lock_row, 0]) knob(); translate([0, -stud_row, 0]) foot(); }').points).toEqual([]);
});

test('the hex pockets hold the bolt heads and the nut', () => {
  const turned = (part, hex) => solid(`intersection() { ${part}; rotate(15) ${hex}; }`).points.length;
  // A head or nut turned 15 degrees runs into its pocket's walls, so none of them can spin.
  expect(turned('shoe()', 'translate([0, 0, -shoe_height]) hexagon(Head_flats, Head_height)')).toBeGreaterThan(0);
  expect(turned('knob()', 'hexagon(Nut_flats, nut_pocket)')).toBeGreaterThan(0);
  expect(solid('intersection() { shoe(); translate([0, 0, -shoe_height - 0.01]) hexagon(Head_flats, Head_height); }').points).toEqual([]);
});

test('Explode separates the assembly and zero puts it back', () => {
  const heights = Explode => compile({ Explode }, result => {
    expect(result.ok).toBe(true);
    return Object.fromEntries(['base', 'sled', 'shoe', 'knob', 'pad'].map(id => [id, range(partVertices(result, id), 2)]));
  });
  const [together, half, apart] = [0, 50, 100].map(heights);
  expect(together.base).toEqual([0, expect.closeTo(13.4, 3)]);
  expect(together.sled[0]).toBeCloseTo(13.7 - 8, 3);
  expect(together.sled[1]).toBeCloseTo(26.1, 3);
  expect(together.shoe[0]).toBeCloseTo(0.4, 3);
  expect(together.pad[0]).toBeCloseTo(-22, 3);
  for (const [a, b] of [[together, half], [half, apart]]) {
    expect(b.base).toEqual(a.base);
    expect(b.sled[0]).toBeGreaterThan(a.sled[0]);
    expect(b.knob[0] - a.knob[0]).toBeGreaterThan(b.sled[0] - a.sled[0]);
    expect(b.shoe[0]).toBeLessThan(a.shoe[0]);
    expect(b.pad[0]).toBeLessThan(a.pad[0]);
  }
  expect(apart.sled[0]).toBeGreaterThan(apart.base[1]);
  expect(apart.shoe[1]).toBeLessThan(apart.base[0]);
});

test('Sled position moves the sled along the travel and leaves the base', () => {
  const ends = Sled_position => compile({ Sled_position }, result => ['base', 'sled', 'shoe', 'knob'].map(id => range(partVertices(result, id), 1)));
  const [near, back] = [ends(0), ends(100)];
  expect(back[0]).toEqual(near[0]);
  for (const i of [1, 2, 3]) expect(near[i][0] - back[i][0]).toBeCloseTo(55, 3);
  expect(back[1][0]).toBeCloseTo(back[0][0], 3);
});

test('the build notes give the bench space, the hardware and the bench holes', () => {
  compile({}, result => {
    expect(result.echo).toContain('needs 159 mm of bench in front of the grinder and is 91 mm wide. The tool rest sits 26.1 mm higher');
    expect(result.echo).toContain('Lock: one M6 x 40 hex bolt');
    expect(result.echo).toContain('They stand 22 mm above the sled, 7.5 mm past their nuts.');
    expect(result.echo).toContain('four M6 x 40 hex bolts and nuts, for a bench up to 23.1 mm thick. Drill the bench 10 mm, 56 mm by 131 mm between centres.');
    expect(result.echo).toContain('9.76 mm across the flats for the bolt heads and 9.98 mm for the knob');
  });
  compile({ Bench_fixing: 'screws' }, result => {
    expect(result.ok).toBe(true);
    expect(result.echo).toContain('Bench: four wood screws, 56 mm by 131 mm between centres.');
    expect(partVertices(result, 'pad')).toEqual([]);
  });
});

test.each([
  [{ Bench_thickness: 25 }, 'The bench bolts are too short for this bench.'],
  [{ Foot_thickness: 14, Stud_length: 25 }, "The tool rest's bolts are too short"],
  [{ Lock_bolt_length: 25 }, 'The lock bolt is too short'],
  [{ Sled_thickness: 12 }, "The sled is too thin over the tool rest's bolt heads."],
  [{ Stud_spacing: 20 }, "The tool rest's bolts are too close together"],
  [{ Stud_spacing: 50, Base_width: 70 }, "The tool rest's bolts are too far apart"],
  [{ Skirt_drop: 13 }, 'The skirts would touch the bench.'],
  [{ Skirt_drop: 5 }, 'The skirts are too short to carry the bevels.'],
  [{ Bevel: 5 }, "The bevels cut too close to the bench bolts' pockets."],
  [{ Shoe_width: 14 }, 'The shoe is too narrow'],
  [{ Shoe_length: 16, Head_flats: 10.4 }, 'The shoe is too short'],
  [{ Base_width: 70, Shoe_width: 26, Bench_fixing: 'screws', Screw_seat: 16, Screw_floor: 4, Bevel: 2 }, "The bench fixings are too close to the shoe's channel."],
  [{ Knob_diameter: 24, Nut_flats: 11 }, 'The knob is too small round its nut.'],
  [{ Bench_fixing: 'screws', Screw_floor: 8 }, "The base is too thin to sink the screws' heads."],
  [{ Bench_fixing: 'screws', Screw_seat: 16 }, "The bevels cut too close to the screws' seats."],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test.each([
  [{ Travel: 20 }], [{ Travel: 120 }], [{ Travel: 98 }], [{ Foot_margin: 18.5, Bevel: 3.6 }], [{ Knob_lobes: 3 }], [{ Knob_lobes: 7, Knob_diameter: 60 }], [{ Washer_thickness: 0 }],
  [{ Foot_back: 60, Foot_front: 30 }], [{ Base_width: 120 }], [{ Bevel: 2 }], [{ Head_flats: 10, Nut_flats: 10, Nut_thickness: 5 }],
])('compiles the model and its drawings with %j', changes => {
  compile(changes, result => expect(result.ok && !result.warnings && !result.geom_errors).toBe(true));
  expect(compileDrawings(configured(changes), render).parts).toHaveLength(5);
});

test('a bench too thick for its bolts names the longer bolt as a fix', async () => {
  const values = { ...defaults(schema), Bench_thickness: 30 };
  const [conflict, ...rest] = await analyzeConflicts(configured({ Bench_thickness: 30 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(rest).toEqual([]);
  expect(conflict.fixes).toContainEqual({ input: 'Bench_bolt_length', value: 50, change: 'raise' });
  expect(conflict.fixes).toContainEqual({ input: 'Bench_thickness', value: 23, change: 'lower' });
});

const drawing = changes => compileDrawings(configured(changes), render);
const sizes = view => Object.fromEntries(view.dimensions.map(d => [`${d.label} ${d.direction[0]}`, Number(dimensionValue(d, view, 'mm').toFixed(3))]));

test('the drawings dimension the assembly, the slide and every printed part', () => {
  const sheet = drawing({ View: 'shoe', Explode: 100, Sled_position: 100 });
  expect(sheet.joint.title).toBe('Slide and lock');
  const view = id => sizes(sheet.views.find(v => v.id === id));
  expect(view('front')).toEqual({ 'Width h': 91, 'Tool rest height v': 26.1, 'Above the bench v': 48.36 });
  expect(view('top')).toMatchObject({ 'Travel v': 55, 'Lock from end v': 82 });
  expect(view('right')).toEqual({ 'Base length h': 159, 'Sled length h': 104 });
  // The marked contact lines are the two bevels, at 45 degrees.
  const { contacts } = sheet.views.find(v => v.id === 'joint-transverse').section;
  expect(contacts.map(([a, b]) => [Math.abs(a[0]), a[2], Math.abs(b[0]), b[2]])).toEqual(Array(2).fill([36, 13.4, 40, expect.closeTo(9.4, 5)]));
  expect(sheet.parts.map(part => [part.id, part.quantity])).toEqual([['base', 1], ['sled', 1], ['knob', 1], ['shoe', 1], ['pad', 4]]);
  const [base, sled, knob, shoe, pad] = sheet.parts.map(part => part.views.map(sizes));
  expect(base[0]).toEqual({ 'Width h': 80, 'Bench bolts h': 56, 'Length v': 159, 'Bench bolts v': 131, 'Slot from end v': 78.75, 'Slot v': 61.5, 'Channel v': 82.2 });
  expect(base[1]).toMatchObject({ 'Flat top h': 72, 'Bevel v': 4, 'Channel h': 18.4, 'Channel depth v': 7.4, 'Lip v': 6 });
  expect(sled[0]).toMatchObject({ 'Stud spacing h': 28.575, 'Studs from end v': 39.65, 'Length v': 104 });
  expect(sled[2]).toEqual({ 'Pocket flats h': 9.76, 'Hole h': 6.5, 'Pocket depth v': 4.4 });
  expect(knob[1]).toEqual({ 'Pocket flats h': 9.98, 'Hole h': 6.5, 'Height v': 20, 'Pocket depth v': 4.2 });
  expect(shoe[1]).toEqual({ 'Pocket flats h': 9.76, 'Hole h': 6.5, 'Floor v': 3, 'Height v': 7 });
  expect(pad).toEqual([{ 'Diameter h': 32, 'Hole h': 6.5 }, { 'Thickness v': 3 }]);
});

test('the drawings use the printed parts\' facets whatever the View, though the assembly view has fewer', () => {
  expect(drawing({ View: 'assembly' })).toEqual(drawing({ View: 'base' }));
});

test('with wood screws the base sheet shows their seats and the pad sheet goes', () => {
  const sheet = drawing({ Bench_fixing: 'screws' });
  expect(sheet.parts.map(part => part.id)).toEqual(['base', 'sled', 'knob', 'shoe']);
  expect(sheet.parts[0].views[2].title).toBe('B / Screw seat');
  expect(sizes(sheet.parts[0].views[2])).toEqual({ 'Seat h': 12, 'Hole h': 5, 'Floor v': 5 });
});
