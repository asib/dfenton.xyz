import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
import { compileDrawings } from '../src/components/cad/drawingCompiler';
import { dimensionValue } from '../src/components/cad/drawings';
import { parseDisplayMesh } from '../src/components/cad/displayMesh';
import { configuredSource, defaults, parseParameters } from '../src/components/cad/parameters';
import { binaryStl } from '../src/components/cad/stl';

const folder = new URL('../public/misc/vacuum-pod/', import.meta.url);
const source = readFileSync(new URL('vacuum-pod.scad', folder), 'utf8');
const metadata = JSON.parse(readFileSync(new URL('meta.json', folder), 'utf8'));
const schema = parseParameters(parameters(source), source);
const configured = changes => configuredSource(source, schema, { ...defaults(schema), ...changes });

const compile = (changes, check) => {
  const result = render(configured(changes));
  try { return check(result); } finally { result.free(); }
};
const vertices = positions => Array.from({ length: positions.length / 3 }, (_, i) => positions.slice(3 * i, 3 * i + 3));
const legend = metadata.customizer.parts.map(part => ({ id: part.id, rgb: part.color.match(/\w\w/g).map(h => parseInt(h, 16)) }));
const groupRgb = group => group.color.slice(0, 3).map(c => Math.round(c * 255));
// The preview vertices of the piece painted exactly `hex`.
const pieceVertices = (result, hex) => {
  const rgb = hex.match(/\w\w/g).map(h => parseInt(h, 16));
  return JSON.parse(result.groups)
    .filter(group => groupRgb(group).every((c, i) => c === rgb[i]))
    .flatMap(group => vertices(result.preview_positions.slice(3 * group.start, 3 * (group.start + group.count))));
};
const extent = (points, axis) => [Math.min(...points.map(p => p[axis])), Math.max(...points.map(p => p[axis]))];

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

test.each(['assembly', 'platform_assembly', 'pod', 'platform'])('every source color in the %s view belongs to a legend part', View => {
  compile({ View }, result => {
    expect(result.ok).toBe(true);
    for (const group of JSON.parse(result.groups)) {
      expect(legend.some(part => part.rgb.every((c, i) => Math.abs(c - groupRgb(group)[i]) <= 3))).toBe(true);
    }
  });
});

test('conditions name real parameters and the values that enable them', () => {
  const names = new Set(schema.map(parameter => parameter.name));
  for (const [name, condition] of Object.entries(metadata.customizer.conditions)) {
    expect(names.has(name)).toBe(true);
    const control = schema.find(parameter => parameter.name === condition.parameter);
    for (const value of condition.values ?? [condition.value]) {
      if (control.control.kind === 'dropdown') expect(control.control.options.map(option => option.value)).toContain(value);
      else expect(typeof value).toBe(typeof control.value);
    }
  }
});

test('each print project is a Bambu Studio project beside the model', () => {
  for (const { file } of metadata.printProjects) {
    const bytes = readFileSync(new URL(file, folder));
    expect(bytes.subarray(0, 2).toString()).toBe('PK');
    // Zip entry names are stored uncompressed.
    expect(bytes.includes('Metadata/project_settings.config')).toBe(true);
  }
});

test('the printable pod is 60 x 75 x 28 mm, bottom face on the bed', () => {
  compile({ View: 'pod' }, result => {
    expect(result.ok).toBe(true);
    const points = vertices(result.positions);
    expect(extent(points, 0)).toEqual([-30, 30]);
    expect(extent(points, 1)).toEqual([-37.5, 37.5]);
    expect(extent(points, 2)).toEqual([0, 28]);
  });
});

// Whether a point is inside the solid: a ray from it, skewed off the axes so
// that it misses edges, crosses the surface an odd number of times.
const solidAt = (result, point) => {
  const p = result.positions;
  const dir = [1, 0.0123, 0.0071];
  const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
  const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  let hits = 0;
  for (let i = 0; i < p.length; i += 9) {
    const a = [p[i], p[i + 1], p[i + 2]];
    const e1 = sub([p[i + 3], p[i + 4], p[i + 5]], a), e2 = sub([p[i + 6], p[i + 7], p[i + 8]], a);
    const h = cross(dir, e2), det = dot(e1, h);
    if (Math.abs(det) < 1e-12) continue;
    const s = sub(point, a), u = dot(s, h) / det;
    if (u < 0 || u > 1) continue;
    const q = cross(s, e1), v = dot(dir, q) / det;
    if (v < 0 || u + v > 1) continue;
    if (dot(e2, q) / det > 0) hits++;
  }
  return hits % 2 === 1;
};
// Whether there's a hole at (x, y) below the duct, 7 mm up, and above it, 22
// mm up, short of the top face's channels.
const holeAt = (result, x, y) => [!solidAt(result, [x, y, 7]), !solidAt(result, [x, y, 22])];
// A 120 mm pod split 3 by 3, its zones 35.3 mm apart, with the hole in the middle one,
// and the platform's dogs two pitches apart to clear it.
const grid3 = { Pod_length: 120, Pod_width: 120, Zones_x: 3, Zones_y: 3, Hole_zone_y: 0, Pitches_x: 2 };

test('at the defaults the hole runs through the pod on the front of the front zone, opposite the port', () => {
  compile({ View: 'pod' }, result => {
    // A 6 mm hole on the front of a 43 mm channel ring, so 21.5 mm in front
    // of the middle, from face to face, with nothing dropping at the back.
    expect(holeAt(result, 0, -21.5)).toEqual([true, true]);
    expect(holeAt(result, 0, 21.5)).toEqual([false, false]);
  });
});

test('a hole in a middle zone runs down to the duct, and a second drops from the duct to the back of the bottom channel', () => {
  compile({ ...grid3, View: 'pod' }, result => {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
    // The middle zone's 17.3 mm channel ring puts the hole 8.7 mm in front of
    // the middle; the bottom channel's 88 mm ring puts the drop 44 mm behind it.
    expect(holeAt(result, 0, -26 / 3)).toEqual([false, true]);
    expect(holeAt(result, 0, 44)).toEqual([true, false]);
    // The duct joins them, 14.7 mm up, under the middle zone.
    expect(solidAt(result, [0, 20, 14.7])).toBe(false);
    expect(solidAt(result, [0, 0, 7])).toBe(true);
  });
});

test('the top cord goes round the whole face, the front zone or a block of zones round the hole', () => {
  const topCord = '#474c55';
  const span = (result, axis) => extent(pieceVertices(result, topCord), axis).map(v => +v.toFixed(1));
  compile({}, result => {
    expect(span(result, 1)).toEqual([-33.7, 33.7]);
  });
  compile({ Cord_zones_y: 1 }, result => {
    expect(result.ok).toBe(true);
    expect(span(result, 1)).toEqual([-33.7, 3.2]);
  });
  // Two zones each way, from the middle zone toward the back right, as the
  // block can't centre on it.
  compile({ ...grid3, Cord_zones_x: 2, Cord_zones_y: 2 }, result => {
    expect(result.ok).toBe(true);
    expect(span(result, 0)).toEqual([-20.8, 56.2]);
    expect(span(result, 1)).toEqual([-20.8, 56.2]);
  });
});

test('the build notes give the zones, the cord lengths and what each seal holds', () => {
  compile({}, result => {
    expect(result.echo).toContain('Seals: cut two 197 mm lengths of 6.35 mm foam cord, one for each face');
    expect(result.echo).toContain("Zones: 1 x 2 on the top face, each 46 x 30.5 mm between the grooves' centre lines.");
    expect(result.echo).toContain('takes in zone 1, 1 (along X from the left, along Y from the front), which has the hole. A block of a zones along X and b along Y takes a cord 2 x (46a + 30.5b) - 17.2 mm long.');
    expect(result.echo).toContain('each face pulls on 27.2 cm2 inside its seal, 27 N for every 0.1 bar of vacuum. The work must cover the top seal, at least 52.4 x 67.4 mm');
    expect(result.echo).toContain("Round the hole's zone alone, the top face pulls on 13.2 cm2, 13 N for every 0.1 bar, with a 136 mm cord, and the work must cover at least 52.4 x 36.9 mm: along X from 26.2 mm left of the middle to 26.2 mm right of the middle, and along Y from 33.7 mm in front of the middle to 3.2 mm behind the middle.");
    expect(result.echo).toContain('A 6 mm hole through the pod, on the front of the hole\'s zone\'s channel, joins the two faces\' channels and the duct');
  });
  compile({ ...grid3, Cord_zones_x: 2, Cord_zones_y: 2 }, result => {
    expect(result.echo).toContain('Zones: 3 x 3 on the top face, each 35.3 x 35.3 mm');
    expect(result.echo).toContain('takes in zone 2, 2 (along X from the left, along Y from the front)');
    expect(result.echo).toContain('Round the 2 x 2 zones the assemblies show, it pulls on 49.1 cm2, 49 N for every 0.1 bar, with a 265 mm cord, and the work must cover at least 77 x 77 mm');
    expect(result.echo).toContain('A 6 mm hole runs from the front of the hole\'s zone\'s channel down to the duct, and another from the duct down to the back of the bottom face\'s channel');
  });
  compile({ Zones_y: 1 }, result => {
    expect(result.echo).not.toContain('Zones:');
    expect(result.echo).not.toContain("Round the hole's zone alone");
  });
});

test('a single zone suits a pod too narrow for two', () => {
  // The platform's dogs move apart to clear the narrower pod's corner stops.
  compile({ Zones_y: 1, Pod_width: 50, Pitches_x: 2 }, result => {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
  });
});

test.each([
  [{ Groove_width: 7 }, "The grooves must be no wider than the cord, or the cord won't grip them."],
  [{ Groove_depth: 3 }, "The grooves must be at least half the cord's diameter deep to hold it."],
  [{ Groove_depth: 6 }, 'The cord must stand at least 0.5 mm proud of each face to seal.'],
  [{ Pod_length: 200, Pod_width: 60, Zones_y: 1, Seal_bend_radius: 40 }, "The seal bend radius can be no more than half the seal's shorter side, 23 mm"],
  [{ Pod_width: 50 }, 'The zones are too narrow along Y for the grooves between them to bend into each zone.'],
  [{ Zones_x: 3 }, 'The zones are too narrow along X for the grooves between them to bend into each zone.'],
  [{ Pod_width: 70 }, "There's no room for a channel inside the grooves round each zone."],
  [{ Pod_length: 120, Zones_x: 2, Hole_zone_x: 3 }, "The hole's zone must be one of the zones along X."],
  [{ Hole_zone_y: 3 }, "The hole's zone must be one of the zones along Y."],
  [{ Cord_zones_x: 2 }, "The top cord can't go round more zones along X than there are."],
  [{ Cord_zones_y: 3 }, "The top cord can't go round more zones along Y than there are."],
  [{ Port_depth: 9.5 }, "The port must run at least 1 mm past the fitting's thread, which reaches 9 mm in"],
  [{ Pod_thickness: 20 }, 'The pod is too thin for the port to run in between its two faces'],
  [{ Hole_diameter: 15 }, 'The hole must stay 1 mm clear of the grooves.'],
  [{ View: 'platform', Stop_height: 3 }, 'The stops must stand at least 1 mm taller than the bottom cord stands proud'],
  [{ View: 'platform', Pitches_x: 0 }, 'The dogs need at least one hole pitch between them.'],
  // A short knob under the fitting clears it only until the vacuum pulls the pod down.
  [{ View: 'platform', Pod_width: 50, Zones_y: 1, Pitches_x: 0, Pitches_y: 1, Knob_diameter: 40, Knob_height: 7 }, "Dog 2's knob would hit the fitting."],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test('the platform is checked in every view, as the drawings always show it', async () => {
  for (const View of ['assembly', 'pod']) {
    compile({ View, Pod_length: 70 }, result => expect(result.error).toContain("Dog 1's knob would hit the pod or a stop."));
  }
  const values = { ...defaults(schema), Pod_length: 70 };
  const [conflict] = await analyzeConflicts(configured({ Pod_length: 70 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(conflict.fixes).toContainEqual({ input: 'Pitches_x', value: 2, change: 'raise' });
});

test('a pod too narrow for a channel round each zone names a wider pod, narrower channels and fewer zones as fixes', async () => {
  const values = { ...defaults(schema), Pod_width: 70 };
  const [conflict, ...rest] = await analyzeConflicts(configured({ Pod_width: 70 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(rest).toEqual([]);
  expect(conflict.message).toContain("There's no room for a channel inside the grooves round each zone.");
  expect(conflict.fixes).toContainEqual({ input: 'Zones_y', value: 1, change: 'lower' });
  expect(conflict.fixes).toContainEqual({ input: 'Pod_width', value: 74, change: 'raise' });
  expect(conflict.fixes.map(fix => fix.input)).toEqual(expect.arrayContaining(['Channel_width', 'Channel_land', 'Rim_width', 'Groove_width']));
});

// Each sheet's dimensions, as 'label: value' in millimetres, rounded to 0.001.
const dimensions = (sheet, views) => views.flatMap(view => view.dimensions.map(d => `${d.label}: ${+dimensionValue(d, view, sheet.units).toFixed(3)}`));

test('the drawings show the pod on its platform, with a sheet for each and a section on the port', () => {
  const sheet = compileDrawings(source, render);
  expect(sheet.units).toBe('mm');
  expect(sheet.views.map(view => view.id)).toEqual(['front', 'top', 'right']);
  expect(dimensions(sheet, sheet.views)).toEqual(expect.arrayContaining([
    'Pod length: 60', 'Platform length: 132', 'Pod thickness: 28', 'Overall height: 34', 'Bed: 6',
    'Pod width: 75', 'Platform width: 86', 'Dog spacing: 96', 'Port centre: 14.714']));
  expect(sheet.parts.map(part => [part.id, part.quantity])).toEqual([['pod', 1], ['platform', 1]]);
  const [pod, platform] = sheet.parts;
  expect(pod.views.map(view => view.id)).toEqual(['part-pod-top', 'part-pod-section', 'part-pod-bottom']);
  expect(dimensions(sheet, pod.views)).toEqual(expect.arrayContaining([
    'Length: 60', 'Width: 75', 'Groove centres: 46', 'Groove centres: 61', 'Zone pitch: 30.5', 'Hole from front: 16',
    'Thickness: 28', 'Port centre: 14.714', 'Port depth: 14', 'Top groove: 3.5', 'Bottom groove: 4.929',
    'Rim: 4', 'Groove: 6', 'Land: 3', 'Channel: 6']));
  // The section on the port splits the pod where the port, duct and hole run.
  expect(pod.views[1].profiles[0].length).toBe(3);
  expect(pod.notes.join(' ')).toContain('Hole 6 on the front of zone 1, 1\'s channel, through the pod');
  expect(dimensions(sheet, platform.views)).toEqual(expect.arrayContaining([
    'Length: 132', 'Width: 86', 'Pocket: 61', 'Pocket: 76', 'Stop wall: 3', 'Dog spacing: 96', 'Rod hole: 7', 'Bed: 6', 'Stops: 6']));
}, 30000);

test('the top face draws its round-bottomed channels by their rims, not their facets', () => {
  const top = compileDrawings(source, render).parts[0].views[0];
  const within = (lines, x0, x1, y0, y1) => lines.filter(([a, b, c, d]) =>
    Math.min(a, c) >= x0 && Math.max(a, c) <= x1 && Math.min(b, d) >= y0 && Math.max(b, d) <= y1);
  // Across the back zone's channel, behind its middle, the only lines are
  // the channel's two rims, 6 mm apart.
  const across = top.lines.filter(([a, b, c, d]) => Math.min(a, c) < 0.5 && Math.max(a, c) > 0.5 && Math.min(b, d) > 18 && Math.max(b, d) < 25);
  expect(across.map(([, b, , d]) => Math.round((b + d) * 5) / 10).sort()).toEqual([18.5, 24.5]);
  // The straight runs reach 0.1 mm into the bends, at x = ±8.1, and stand
  // about 0.01 mm proud of the bends' facets there: too small a step to draw.
  for (const x of [-8.1, 8.1]) expect(within(top.lines, x - 0.05, x + 0.05, 18, 25)).toEqual([]);
}, 30000);

test('a 3 x 3 grid draws its zone pitch, the hole in the middle zone and the drop', () => {
  const sheet = compileDrawings(configured(grid3), render);
  const pod = sheet.parts[0];
  expect(dimensions(sheet, pod.views)).toEqual(expect.arrayContaining([
    'Zone pitch: 35.333', 'Hole from front: 51.333', 'Drop from back: 16']));
  expect(pod.views[0].guides).toHaveLength(4);
  expect(pod.notes.join(' ')).toContain("Hole 6 on the front of zone 2, 2's channel, down to the duct; a second drops from the duct to the back of the bottom face's channel");
}, 30000);
