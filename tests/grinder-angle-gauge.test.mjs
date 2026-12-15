import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
import { parseDisplayMesh } from '../src/components/cad/displayMesh';
import { compileDrawings } from '../src/components/cad/drawingCompiler';
import { dimensionValue } from '../src/components/cad/drawings';
import { configuredSource, defaults, parseParameters } from '../src/components/cad/parameters';
import { binaryStl } from '../src/components/cad/stl';

const folder = new URL('../public/misc/grinder-angle-gauge/', import.meta.url);
const source = readFileSync(new URL('grinder-angle-gauge.scad', folder), 'utf8');
const metadata = JSON.parse(readFileSync(new URL('meta.json', folder), 'utf8'));
const schema = parseParameters(parameters(source), source);
const configured = changes => configuredSource(source, schema, { ...defaults(schema), ...changes });

const compile = (changes, check) => {
  const result = render(configured(changes));
  try { return check(result); } finally { result.free(); }
};
const vertices = positions => Array.from({ length: positions.length / 3 }, (_, i) => positions.slice(3 * i, 3 * i + 3));
const range = (points, axis) => points.reduce(([low, high], p) => [Math.min(low, p[axis]), Math.max(high, p[axis])], [Infinity, -Infinity]);
// The model's modules with `body` in place of the geometry it draws.
const solid = (body, changes = {}) => {
  const text = configured(changes), end = text.indexOf('\nif (drawing) {');
  expect(end).toBeGreaterThan(0);
  const result = render(`${text.slice(0, end)}\n${body}`);
  try { return vertices(Array.from(result.positions)); } finally { result.free(); }
};
const legend = metadata.customizer.parts.map(part => ({ id: part.id, rgb: part.color.match(/\w\w/g).map(h => parseInt(h, 16)) }));
// The sole where it sits with the slot closed on a tool t thick.
const placedSole = t => `translate([O[0] - slide(${t}) * uf[0], O[1] - slide(${t}) * uf[1], Plate_thickness]) sole_left();`;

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

test.each(['assembly', 'block', 'sole', 'knob'])('every source color in the %s view belongs to a legend part', View => {
  compile({ View }, result => {
    expect(result.ok).toBe(true);
    for (const group of JSON.parse(result.groups)) {
      const rgb = group.color.slice(0, 3).map(c => Math.round(c * 255));
      expect(legend.some(part => part.rgb.every((c, i) => Math.abs(c - rgb[i]) <= 1))).toBe(true);
    }
  });
});

// Sizes and volumes (cm³) of the parts as they were first exported to print.
test.each([
  ['block', [121.29, 26.8, 74], 85.04],
  ['sole', [49.94, 24, 70], 38.85],
  ['knob', [29, 26.7, 16], 7.56],
])('the %s stands on the bed, closed, at its size', (View, size, volume) => {
  compile({ View }, result => {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
    const points = vertices(Array.from(result.positions));
    size.forEach((length, axis) => {
      const [low, high] = range(points, axis);
      expect(high - low).toBeCloseTo(length, 1);
    });
    expect(range(points, 2)[0]).toBeCloseTo(0, 4);
    let enclosed = 0;
    const area = [0, 0, 0];
    for (let i = 0; i < points.length; i += 3) {
      const [a, b, c] = points.slice(i, i + 3);
      [0, 1, 2].forEach(k => {
        const [m, n] = [(k + 1) % 3, (k + 2) % 3];
        const cross = (b[m] - a[m]) * (c[n] - a[n]) - (b[n] - a[n]) * (c[m] - a[m]);
        area[k] += cross / 2; enclosed += a[k] * cross / 6;
      });
    }
    area.forEach(value => expect(value).toBeCloseTo(0, 1));
    expect(Math.abs(enclosed / 1000 - volume)).toBeLessThan(0.02);
  });
});

test('a left-hand gauge is the mirror image of a right-hand one', () => {
  for (const View of ['block', 'sole']) {
    const [right, left] = ['right', 'left'].map(Plate_side => compile({ View, Plate_side, Label: false }, result => vertices(Array.from(result.positions))));
    expect(range(left, 0)[0]).toBeCloseTo(-range(right, 0)[1], 3);
    expect(range(left, 0)[1]).toBeCloseTo(-range(right, 0)[0], 3);
    const key = p => p.map(n => (Math.round(n * 100) / 100 + 0).toFixed(2)).join();
    const mirrored = new Set(right.map(([x, y, z]) => key([-x, y, z])));
    expect(left.every(p => mirrored.has(key(p)))).toBe(true);
  }
});

// Work out the bevel from the parts' meshes alone. Push a wheel up into the
// block's saddle until it rests on two points, take the sole's foot as the
// rest, lay a tool on the rest, and measure the chord between where the tool's
// two faces meet the wheel.
function measuredBevel(block, sole, radius, thickness, near) {
  const body = block.filter(p => p[2] > 8 && p[2] < 80);
  // The highest the wheel's centre can sit, at cx, without cutting into the block.
  const seat = cx => Math.min(...body.map(([x, y]) => Math.abs(x - cx) < radius ? y - Math.sqrt(radius ** 2 - (x - cx) ** 2) : Infinity));
  let [low, high] = [near - 10, near + 10];
  while (high - low > 1e-7) {
    const a = low + (high - low) / 3, b = high - (high - low) / 3;
    if (seat(a) < seat(b)) low = a; else high = b;
  }
  const cx = (low + high) / 2, cy = seat(cx), rest = range(sole, 1)[0];
  const face = y => cx - Math.sqrt(radius ** 2 - (y - cy) ** 2);
  return Math.atan2(thickness, face(rest + thickness) - face(rest)) * 180 / Math.PI;
}

test.each([
  [{}, 0.05], [{ Bevel_angle: 30 }, 0.05], [{ Bevel_angle: 35 }, 0.08], [{ Wheel_diameter: 152.4 }, 0.17], [{ Thickness_min: 3, Thickness_max: 6 }, 0.01],
])('the parts of %j set their bevel angle as closely as the build notes say', (changes, stated) => {
  compile(changes, result => expect(Number(result.echo.match(/within ([\d.]+)°/)[1])).toBe(stated));
  let worst = 0;
  const { Bevel_angle, Wheel_diameter, Thickness_min, Thickness_max, Ramp_angle } = { ...defaults(schema), ...changes };
  const block = solid('block_left();', { ...changes, Label: false });
  const along = p => p[0] * Math.cos(Ramp_angle * Math.PI / 180) + p[1] * Math.sin(Ramp_angle * Math.PI / 180);
  const across = p => p[1] * Math.cos(Ramp_angle * Math.PI / 180) - p[0] * Math.sin(Ramp_angle * Math.PI / 180);
  const near = Wheel_diameter / 2 * Math.sin(Bevel_angle * Math.PI / 180);  // roughly where the wheel sits
  const jaw = Math.min(...block.filter(p => p[2] > 8).map(along));
  for (let t = Thickness_min; t <= Thickness_max; t += 1) {
    const sole = solid(placedSole(t), changes);
    worst = Math.max(worst, Math.abs(measuredBevel(block, sole, Wheel_diameter / 2, t, near) - Bevel_angle));
    // The slot is as wide as the tool: the sole's jaw is the front of its upright, well above the ramp.
    const middle = sole.filter(p => p[2] > 10 && p[2] < 80);
    const ramp = across(middle.reduce((front, p) => p[0] > front[0] || (p[0] === front[0] && p[1] > front[1]) ? p : front));
    expect(jaw - Math.max(...middle.filter(p => across(p) > ramp + 5).map(along))).toBeCloseTo(t, 2);
  }
  expect(Math.abs(worst - stated)).toBeLessThan(0.01);
});

test('the sole slides on the ramp without cutting into the block or the wheel', () => {
  for (const t of [2, 5, 8]) {
    // Lowered 0.02 mm square to the ramp the sole clears the block; raised, it meets the ramp.
    const moved = by => solid(`intersection() { block_left(); translate([${-by} * nv[0], ${-by} * nv[1], 0.01]) ${placedSole(t)} }`);
    expect(moved(0.02)).toEqual([]);
    expect(moved(-0.05).length).toBeGreaterThan(0);
    expect(solid(`intersection() { translate([xc, -d, 0]) cylinder(r = R + 1, h = 100, $fn = 180); ${placedSole(t)} }`)).toEqual([]);
    // The bolt passes through the sole's hole and the side plate's slot.
    expect(solid(`intersection() { union() { block_left(); ${placedSole(t)} } translate([C[0] - slide(${t}) * uf[0], C[1] - slide(${t}) * uf[1], -5]) cylinder(d = bolt_d, h = 60); }`)).toEqual([]);
  }
});

test('the hex pockets stop the bolt and the nut turning', () => {
  const turned = (part, hex) => solid(`intersection() { ${part}; ${hex} }`).length;
  const head = angle => `translate([sC[0], sC[1], Block_width - head_h]) rotate(Ramp_angle + 30 + ${angle}) hexagon(head_flats, head_h + 1);`;
  expect(turned('sole_left()', head(0))).toBe(0);
  expect(turned('sole_left()', head(20))).toBeGreaterThan(0);
  expect(turned('knob()', 'translate([0, 0, -1]) hexagon(Nut_flats, nut_pocket + 0.95);')).toBe(0);
  expect(turned('knob()', 'translate([0, 0, -1]) rotate(15) hexagon(Nut_flats, nut_pocket + 0.95);')).toBeGreaterThan(0);
});

test('Explode separates the gauge and leaves the wheel, the rest and the block', () => {
  const extents = Explode => compile({ Explode }, result => {
    expect(result.ok).toBe(true);
    const positions = Array.from(result.preview_positions);
    return Object.fromEntries(legend.map(({ id, rgb }) => [id, range(JSON.parse(result.groups)
      .filter(group => group.color.slice(0, 3).every((c, i) => Math.abs(Math.round(c * 255) - rgb[i]) <= 1))
      .flatMap(group => vertices(positions.slice(3 * group.start, 3 * (group.start + group.count)))), 0)]));
  });
  const [together, half, apart] = [0, 50, 100].map(extents);
  // A right-hand gauge: the side plate's outer face is at X=0 and the sole reaches -74.
  expect(together.sole).toEqual([expect.closeTo(-74, 3), expect.closeTo(-4, 3)]);
  expect(together.knob).toEqual([expect.closeTo(2.26, 2), expect.closeTo(18.26, 2)]);
  for (const id of ['block', 'wheel', 'rest']) expect(apart[id]).toEqual(together[id]);
  expect(half.sole[0]).toBeCloseTo(-104, 3);
  expect(apart.sole[0]).toBeCloseTo(-134, 3);
  expect(apart.knob[0]).toBeGreaterThan(half.knob[0]);
});

test('the build notes give the accuracy and the hardware', () => {
  compile({}, result => {
    expect(result.echo).toContain('Sets a 25° bevel for tools 2 to 8 mm thick on a 203.2 mm wheel. By its geometry the gauge is within 0.05°');
    expect(result.echo).toContain('one M6 hex bolt 70 mm long, a washer, and a nut pressed into the knob. The bolt reaches 3.1 mm past the nut.');
    expect(result.echo).toContain('sits 13.6 mm deep in the sole, in a pocket 10.4 mm across the flats.');
    expect(result.echo).toContain('the nut stands 0.66 mm proud');
  });
  compile({ Bolt: 'quarter' }, result => {
    expect(result.ok).toBe(true);
    expect(result.echo).toContain('one 1/4-20 hex bolt 70 mm long');
  });
});

test.each([
  [{ Thickness_min: 5, Thickness_max: 5 }, 'The thickest tool must be thicker than the thinnest.'],
  [{ Bevel_angle: 15, Wheel_diameter: 150 }, 'The bevel angle is too low for this wheel'],
  [{ Bevel_angle: 15, Wheel_diameter: 250 }, 'There is no room for the lip at this angle.'],
  [{ Knob_diameter: 34 }, 'The knob is too wide: it would rub on the rest.'],
  [{ Knob_height: 10, Nut_thickness: 6 }, 'The knob is too short to grip above its nut.'],
  [{ Nut_flats: 12, Knob_diameter: 24 }, 'The knob is too narrow round its nut.'],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test.each([
  [{ Bevel_angle: 20 }], [{ Bevel_angle: 45 }], [{ Plate_side: 'left', Bevel_angle: 30 }], [{ Lip: false }], [{ Block_width: 50, Bolt_length: 50 }],
  [{ Wheel_diameter: 152.4 }], [{ Wheel_diameter: 254 }], [{ Bolt: 'quarter', Nut_flats: 11.11 }], [{ Ramp_angle: 30 }], [{ Plate_thickness: 8 }],
])('compiles the model and its drawings with %j', changes => {
  compile(changes, result => expect(result.ok && !result.warnings && !result.geom_errors).toBe(true));
  expect(compileDrawings(configured(changes), render).parts).toHaveLength(3);
});

test('the defaults report no conflicts', async () => {
  expect(await analyzeConflicts(configured({}), conflictInputs(schema, defaults(schema)), render, { precision: 0.1 })).toEqual([]);
});

test('a knob too wide for the bolt names the narrower knob and more room as fixes', async () => {
  const values = { ...defaults(schema), Knob_diameter: 34 };
  const [conflict, ...rest] = await analyzeConflicts(configured({ Knob_diameter: 34 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(rest).toEqual([]);
  expect(conflict.fixes).toContainEqual({ input: 'Knob_diameter', value: 30, change: 'lower' });
  expect(conflict.fixes).toContainEqual({ input: 'Knob_swing', value: 17, change: 'raise' });
});

test.each(['right', 'left'])('the drawings of a %s-hand gauge dimension the gauge and each part', Plate_side => {
  const sheet = compileDrawings(configured({ Plate_side, View: 'knob', Explode: 100, Tool_thickness: 7 }), render);
  const sizes = view => Object.fromEntries(view.dimensions.map(d => [`${d.label} ${d.direction[0]}`, Number(dimensionValue(d, view, 'mm').toFixed(2))]));
  const view = id => sheet.views.find(v => v.id === id);
  expect(sizes(view('front'))).toEqual({ 'Gauge h': 74, 'With knob h': 92.26, 'Height v': 27.78 });
  expect(sizes(view('joint-transverse'))).toEqual({ 'Bolt h': 70, 'Sole h': 70, 'Plate h': 4 });
  // The marked contact is the ramp, at the ramp's angle.
  const [[a, b]] = view('joint-longitudinal').section.contacts;
  expect(Math.atan2(b[2] - a[2], b[1] - a[1]) * 180 / Math.PI).toBeCloseTo(33.8, 2);
  expect(sheet.parts.map(part => [part.id, part.quantity])).toEqual([['block', 1], ['sole', 1], ['knob', 1]]);
  const [block, sole, knob] = sheet.parts.map(part => part.views.map(sizes));
  expect(block[0]).toMatchObject({ 'Length h': 121.29, 'Height v': 26.8 });
  expect(block[1]).toEqual({ 'Block h': 70, 'Side plate h': 4, 'Overall h': 74 });
  expect(sole[0]).toMatchObject({ 'Overall h': 49.94, 'Height v': 24, 'Bolt height v': 16 });
  expect(sole[1]).toEqual({ 'Width h': 70, 'Pocket depth h': 13.6, 'Hole v': 6.5 });
  expect(knob[1]).toEqual({ 'Height h': 16, 'Pocket depth h': 4.2, 'Pocket flats v': 9.98, 'Hole v': 6.5 });
});
