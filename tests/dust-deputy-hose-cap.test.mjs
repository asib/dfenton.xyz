import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
import { parseDisplayMesh } from '../src/components/cad/displayMesh';
import { compileDrawings } from '../src/components/cad/drawingCompiler';
import { dimensionValue } from '../src/components/cad/drawings';
import { configuredSource, defaults, parseParameters } from '../src/components/cad/parameters';
import { binaryStl } from '../src/components/cad/stl';

const folder = new URL('../public/misc/dust-deputy-hose-cap/', import.meta.url);
const source = readFileSync(new URL('dust-deputy-hose-cap.scad', folder), 'utf8');
const metadata = JSON.parse(readFileSync(new URL('meta.json', folder), 'utf8'));
const schema = parseParameters(parameters(source), source);
const configured = changes => configuredSource(source, schema, { ...defaults(schema), ...changes });

const compile = (changes, check) => {
  const result = render(configured(changes));
  try { return check(result); } finally { result.free(); }
};
const triangles = positions => Array.from({ length: positions.length / 9 }, (_, i) =>
  [0, 1, 2].map(v => Array.from(positions.slice(9 * i + 3 * v, 9 * i + 3 * v + 3))));
const radius = ([x, y]) => Math.hypot(x, y);
const sub = (a, b) => a.map((n, i) => n - b[i]);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const legend = metadata.customizer.parts.map(part => ({ id: part.id, rgb: part.color.match(/\w\w/g).map(h => parseInt(h, 16)) }));
const colorsOf = result => JSON.parse(result.groups).map(group => {
  const rgb = group.color.slice(0, 3).map(c => Math.round(c * 255));
  return legend.find(part => part.rgb.every((c, i) => Math.abs(c - rgb[i]) <= 3))?.id;
});

// The hose ends, as measured, and the cap's fixed choices: the source's constants.
const ridgidOd = z => 57.37 + (58.37 - 57.37) * (34.1 - z) / 33;      // its stop, the stem's step, at the front face
const dewaltOd = z => 56.67 + (58.18 - 56.67) * (26.5 - z) / 48;      // its stop, the peg, at the front face
const hookZ = 34.1 - 18.8;                                             // the hook's back face
const hoseUnderHook = ridgidOd(hookZ) / 2;
const hookAtRest = hoseUnderHook + 2.78, hookPressed = hoseUnderHook + 4.76;
const barbZ = 26.5 - 21.98;
const barUnder = dewaltOd(barbZ) / 2 + 6.35 + 2.66 + 0.4;             // gap under the clip, the clip, clearance
const grooveBottom = dewaltOd(2.4 + 1.6) / 2 + 2.62 - 0.27;            // an O-ring's cord, less the DeWalt end's squeeze

// Vertices within 17 degrees of -Y, clear of the DeWalt loop, the lowered surface under its clip and the slots, at height z.
const radiiAt = (tris, z) => {
  const r = tris.flat().filter(p => p[1] < -1 && Math.abs(p[0]) < 10 && Math.abs(p[2] - z) < 1e-4).map(radius);
  return [Math.max(...r), Math.min(...r)];
};
const closed = tris => {
  const edges = new Map();
  const key = p => p.map(n => n.toFixed(4)).join(',');
  for (const t of tris) for (let i = 0; i < 3; i++) {
    const a = key(t[i]), b = key(t[(i + 1) % 3]);
    edges.set(`${a}|${b}`, (edges.get(`${a}|${b}`) ?? 0) + 1);
  }
  return [...edges].every(([edge, count]) => {
    const [a, b] = edge.split('|');
    return count === 1 && edges.get(`${b}|${a}`) === 1;
  });
};
// Volume in cm³, and the steepest downward-facing face, in degrees from vertical, off the bed. The
// bed takes faces within 1e-6 mm of it: the DeWalt bar's lead-in, cut by a rotated prism, leaves its
// front face a rounding error off z = 0.
const onBed = p => Math.abs(p[2]) < 1e-6;
const solidity = tris => {
  let volume = 0, steepest = 0;
  for (const [a, b, c] of tris) {
    volume += a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]);
    const n = cross(sub(b, a), sub(c, a)), z = n[2] / Math.hypot(...n);
    if (z < 0 && ![a, b, c].every(onBed)) steepest = Math.max(steepest, Math.asin(-z) * 180 / Math.PI);
  }
  return [volume / 6000, steepest];
};

test('the saved STL and colored display match a fresh default compilation', () => {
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

test.each([['assembly', ['cap', 'seal']], ['cap', ['cap']], ['seal', ['seal']]])('the %s view shows %j in the legend\'s colors', (View, parts) => {
  compile({ View }, result => expect(colorsOf(result).sort()).toEqual(parts));
});

// The printed files held 23.599 and 0.982 cm³; this cap leaves out two stubs of the DeWalt loop's legs,
// 0.021 cm³ in all, that stood inside the sleeve's bore.
test.each([
  ['cap', [-34.525, -34.525, 0], [34.525, barUnder + 3, 47], 23.578],
  ['seal', [-(grooveBottom + 0.1), -(grooveBottom + 0.1), 0], [grooveBottom + 0.1, grooveBottom + 0.1, 3.994], 0.982],
])('the %s prints front face down as one closed solid with no overhang past 40 degrees', (View, min, max, volume) => {
  compile({ View }, result => {
    const tris = triangles(result.positions);
    expect(closed(tris)).toBe(true);
    const points = tris.flat();
    for (const c of [0, 1, 2]) {
      expect(Math.min(...points.map(p => p[c]))).toBeCloseTo(min[c], 3);
      expect(Math.max(...points.map(p => p[c]))).toBeCloseTo(max[c], 3);
    }
    const [cm3, steepest] = solidity(tris);
    expect(cm3).toBeCloseTo(volume, 3);
    expect(steepest).toBeGreaterThan(24);
    expect(steepest).toBeLessThanOrEqual(40.001);
  });
});

// The lowered surface under the DeWalt clip follows the catch's edge, so no setting leaves the crest
// overhanging it.
test.each([[{ Catch_room: 0.4 }], [{ Catch_room: 2 }], [{ Catch_crest: 3.6 }], [{ Catch_crest: 4.75 }]])(
  'with %j the cap has no overhang past 40 degrees', changes => {
    compile({ View: 'cap', ...changes }, result => expect(solidity(triangles(result.positions))[1]).toBeLessThanOrEqual(40.001));
  });

test('the bore fits the RIDGID end with 0.3 mm to spare, and the sleeve the 64 mm inlet with 0.25 mm', () => {
  compile({ View: 'cap' }, result => {
    const tris = triangles(result.positions);
    const at = z => radiiAt(tris, z).map(r => Number(r.toFixed(4)));
    const bore = z => Number(((ridgidOd(z) + 0.3) / 2).toFixed(4));
    expect(at(25)).toEqual([32.125, bore(25)]);   // the bore ends 25 mm in, at the inlet's rim
    expect(at(0.3 / Math.tan(40 * Math.PI / 180))[1]).toBe(bore(0));  // under a 0.3 mm lead-in
    expect(at(47)).toEqual([34.525, 32.925]);      // the sleeve's end, with its 0.8 mm lead-in
    expect(at(47 - 1.5 - 0.5 - 14.5)).toEqual([34.525, 34.025]);  // the clamp seat, 0.5 mm deep
    expect(at(2.4)[0]).toBeCloseTo(grooveBottom, 4);  // the seal groove
    // Nothing stands in the sleeve's bore, the DeWalt loop's legs included, so the inlet's rim reaches the step.
    expect(tris.flat().filter(p => p[2] > 25 + 1e-4 && radius(p) < 32)).toEqual([]);
  });
});

test('the RIDGID hook climbs a crest it can clear with the lever pressed, then drops into the groove behind it', () => {
  compile({ View: 'cap' }, result => {
    const tris = triangles(result.positions);
    const crest = radiiAt(tris, hookZ - 1.2)[0];   // the catch's edge, 1.2 mm in front of the hook
    expect(crest).toBeCloseTo(hoseUnderHook + 4.6, 4);
    expect(crest).toBeGreaterThan(hookAtRest);
    expect(crest).toBeLessThan(hookPressed);
    // The groove floor is 0.7 mm under the hook at rest, from under the edge to 1 mm past the 5 mm tooth.
    const floor = tris.flat().filter(p => p[1] < -1 && p[2] > hookZ - 1.2 + 1e-3 && p[2] < hookZ + 6 + 1e-4).map(radius);
    expect(Math.max(...floor)).toBeCloseTo(hookAtRest - 0.7, 4);
    expect(radiiAt(tris, hookZ + 6)[0]).toBeCloseTo(hookAtRest - 0.7, 4);
  });
  compile({ View: 'cap', Catch_crest: 4.45, Catch_room: 0.8 }, result => {
    expect(radiiAt(triangles(result.positions), hookZ - 0.8)[0]).toBeCloseTo(hoseUnderHook + 4.45, 4);
  });
});

test('the DeWalt clip passes under the loop\'s bar and its barb rises behind it', () => {
  compile({ View: 'cap' }, result => {
    const points = triangles(result.positions).flat();
    // The bar, below the legs' tops and past the lowered surface's edges on the legs' inner faces:
    // its underside, and its back face 0.5 mm in front of the barb.
    const loop = points.filter(p => p[1] > 37.95 && p[2] < 26);
    expect(Math.min(...loop.map(p => p[1]))).toBeCloseTo(barUnder, 4);
    expect(Math.max(...loop.filter(p => p[1] > barUnder + 0.5).map(p => p[2]))).toBeCloseTo(barbZ - 0.5, 4);
    // Between the legs, nothing but the bar stands over the lowered surface.
    const between = points.filter(p => Math.abs(p[0]) < 9.875 - 1e-4 && p[1] > 0);
    expect(Math.max(...between.filter(p => p[1] < barUnder - 1 && p[2] < 6).map(p => p[1]))).toBeCloseTo(32.5, 4);
    expect(Math.max(...between.filter(p => p[1] < barUnder - 1 && p[2] > 7 && p[2] < 14.3).map(p => p[1]))).toBeCloseTo(31.5, 4);
    // The barb stands 2.13 mm above the clip, which reaches the bar's underside less 0.4 mm.
    expect(dewaltOd(barbZ) / 2 + 6.35 + 2.66 + 2.13 - barUnder).toBeCloseTo(1.73, 2);
    // The loop is 25.75 mm wide: the 18.25 mm clip, 0.75 mm each side and 3 mm legs.
    expect(Math.max(...points.filter(p => p[1] > 34.6).map(p => Math.abs(p[0])))).toBeCloseTo(12.875, 4);
  });
});

test('the seal\'s lip reaches 0.4 mm inside the DeWalt end, and its base sits 0.1 mm into the groove\'s bottom', () => {
  compile({ View: 'seal' }, result => {
    const points = triangles(result.positions).flat();
    const radii = points.map(radius);
    expect(Math.min(...radii)).toBeCloseTo(dewaltOd(4) / 2 - 0.4, 4);
    expect(Math.max(...radii)).toBeCloseTo(grooveBottom + 0.1, 4);
    // The front inner edge sits 0.3 mm outside the RIDGID end, and the tip 2.52 mm up a 25 degree slant from it.
    const front = points.filter(p => p[2] === 0).map(radius);
    expect(Math.min(...front)).toBeCloseTo(ridgidOd(2.45) / 2 + 0.3, 4);
    const tip = points.filter(p => Math.abs(radius(p) - (dewaltOd(4) / 2 - 0.4)) < 1e-3);
    expect(tip[0][2]).toBeCloseTo((ridgidOd(2.45) / 2 + 0.3 - dewaltOd(4) / 2 + 0.4) / Math.tan(25 * Math.PI / 180), 4);
  });
  compile({ View: 'seal', Lip_interference: 0.6 }, result => {
    expect(Math.min(...triangles(result.positions).flat().map(radius))).toBeCloseTo(dewaltOd(4) / 2 - 0.6, 4);
  });
});

test('the seal sits in its groove, and Explode moves it out of the front without changing the cap', () => {
  const zRange = (result, id) => {
    const group = JSON.parse(result.groups)[colorsOf(result).indexOf(id)];
    const z = Array.from(result.preview_positions.slice(3 * group.start, 3 * (group.start + group.count))).filter((_, i) => i % 3 === 2);
    return [Math.min(...z), Math.max(...z)].map(n => Number(n.toFixed(3)));
  };
  compile({}, result => {
    expect(zRange(result, 'seal')).toEqual([2.45, 6.444]);
    expect(zRange(result, 'cap')).toEqual([0, 47]);
  });
  compile({ Explode: 100 }, result => {
    expect(zRange(result, 'seal')).toEqual([-12.55, -8.556]);
    expect(zRange(result, 'cap')).toEqual([0, 47]);
  });
});

test('the dimensions panel lists the cap\'s sizes and both hose ends', () => {
  compile({}, result => {
    for (const line of [
      "Bore: 58.7 mm across at the front face, narrowing to 57.95 mm at the inlet's rim, 25 mm in",
      'Sleeve: 64.25 mm inside, 69.05 mm outside, 22 mm over the inlet; 6 slots; clamp seat 14.5 mm wide, 30.5 to 45 mm from the front',
      'Seal groove: 2.4 to 5.6 mm from the front, 62.08 mm across at the bottom',
      'TPU seal: 62.28 mm outside, 58.93 mm inside at the front, lip tip 56.58 mm across, 3.99 mm tall',
      'DeWalt loop: bar 25.75 mm wide, underside 38.09 mm from the axis, 4.02 mm long; the barb rises 1.73 mm behind it',
      'RIDGID catch: crest 67.14 mm across, edge at 14.1 mm from the front; groove floor 62.1 mm across, to 21.3 mm',
      'Overall: 69.05 mm across the sleeve, 47 mm long',
      "DeWalt hose end: 56.67 mm across at the tip, 58.18 mm at 48 mm back; the peg stops it 26.5 mm from the tip; the barb's back face is 21.98 mm from the tip, 6.35 mm over the hose",
      "RIDGID hose end: 57.37 mm across at the tip, 58.37 mm at 33 mm back; the stem's step stops it 34.1 mm from the tip; the hook's back face is 18.8 mm from the tip, 2.78 mm over the hose (4.76 mm with the lever pressed)",
    ]) expect(result.echo).toContain(line);
  });
});

test.each([
  [{ Catch_crest: 4.8 }, 'The RIDGID crest must be lower than the hook lifts with the lever pressed.'],
  [{ Catch_crest: 3.5 }, 'The RIDGID crest must stand above the band in front of it.'],
  [{ Sleeve_wall: 1.6 }, 'The clamp seat must leave a wall under it.'],
  [{ Inlet_diameter: 65.25 }, 'The RIDGID groove must leave a wall over the inside of the sleeve.'],
  [{ Sleeve_length: 18, Clamp_width: 16 }, 'The clamp seat must stay behind the RIDGID groove.'],
  [{ Lip_angle: 15 }, "The seal's lip must join its base above the front face."],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test('a clamp seat over the RIDGID groove names the sleeve, the seat and the inlet as fixes', async () => {
  const changes = { Sleeve_length: 18, Clamp_width: 16 };
  const [conflict, ...rest] = await analyzeConflicts(configured(changes), conflictInputs(schema, { ...defaults(schema), ...changes }), render, { precision: 0.05 });
  expect(rest).toEqual([]);
  expect(conflict.message).toBe('The clamp seat must stay behind the RIDGID groove.');
  expect(conflict.fixes).toEqual([
    { input: 'Inlet_diameter', value: 63.25, change: 'lower' },
    { input: 'Sleeve_length', value: 18.5, change: 'raise' },
    { input: 'Sleeve_wall', value: 2, change: 'lower' },
    { input: 'Clamp_width', value: 15.5, change: 'lower' },
  ]);
});

// Drawings take a second or two each to compile.
const SLOW = 60000;
const drawing = changes => compileDrawings(configured(changes), render);
const dimensions = views => {
  const out = {};
  for (const view of views) for (const d of view.dimensions) (out[d.label] ??= []).push(dimensionValue(d, view, 'mm'));
  return out;
};
const expectDimensions = (views, expected) => {
  const actual = dimensions(views);
  expect(Object.keys(actual).sort()).toEqual(Object.keys(expected).sort());
  for (const [label, values] of Object.entries(expected)) {
    expect(actual[label]).toHaveLength(values.length);
    values.forEach((value, i) => expect(actual[label][i]).toBeCloseTo(value, 3));
  }
};
// Whether (u, v) lies inside a section view's contours, holes included.
const solid = (view, u, v) => view.profiles.some(loops => {
  let inside = false;
  for (const loop of loops) for (let i = 0, j = loop.length - 1; i < loop.length; j = i++) {
    const a = loop[i], b = loop[j];
    if ((a[1] > v) !== (b[1] > v) && u < (b[0] - a[0]) * (v - a[1]) / (b[1] - a[1]) + a[0]) inside = !inside;
  }
  return inside;
});

test('the drawings have the assembly views, a cap sheet and a seal sheet', () => {
  const sheet = drawing();
  expect(sheet.views.map(v => [v.id, v.title])).toEqual([['front', 'Front'], ['top', 'Top / sleeve end'], ['right', 'Right / DeWalt loop']]);
  expectDimensions(sheet.views, { Overall: [47, 34.525 + barUnder + 3], 'Catch edge': [14.1], Crest: [2 * hoseUnderHook + 9.2],
    Sleeve: [69.05], Bar: [25.75, barbZ - 0.5], Loop: [27] });
  expect(sheet.parts.map(p => [p.id, p.title, p.quantity])).toEqual([['cap', 'Cap', 1], ['seal', 'TPU seal', 1]]);
  const [cap, seal] = sheet.parts;
  expect(cap.views.map(v => [v.title, Boolean(v.section)])).toEqual([['A-A / Section through the axis and the DeWalt loop', true],
    ['B / RIDGID catch', true], ['C / DeWalt loop and seal groove', true]]);
  expectDimensions([cap.views[0]], { 'Catch edge': [14.1], 'Groove end': [21.3], Bore: [25], Overall: [47], Bar: [barbZ - 0.5],
    'Clamp seat': [14.5], 'Bore at front': [ridgidOd(0) + 0.3], 'Bore at rim': [ridgidOd(25) + 0.3], 'Seal groove': [2 * grooveBottom],
    Sleeve: [69.05], 'Sleeve inside': [64.25] });
  expectDimensions([cap.views[1]], { Crest: [1 + (4.6 - 3.55) / Math.tan(30 * Math.PI / 180)], Groove: [7.2], Lift: [4.6 - 3.55], Step: [2.52] });
  expectDimensions([cap.views[2]], { 'Groove start': [2.4], 'Seal groove': [3.2], Bar: [barbZ - 0.5, 3], 'Clip room': [barUnder - 32.5],
    'Groove depth': [grooveBottom - (ridgidOd(2.4 + 3.2) + 0.3) / 2] });
  expect(seal.views.map(v => [v.title, Boolean(v.section)])).toEqual([['A-A / Section through the axis', true], ['B / Profile', true]]);
  const tip = dewaltOd(4) / 2 - 0.4, front = ridgidOd(2.45) / 2 + 0.3;
  expectDimensions([seal.views[0]], { Outside: [2 * grooveBottom + 0.2], 'Front inside': [2 * front], 'Lip tip': [2 * tip], Height: [3.994] });
  expectDimensions([seal.views[1]], { 'Lip tip': [(front - tip) / Math.tan(25 * Math.PI / 180)], Base: [3.1, 0.85], Height: [3.994],
    'Front face': [grooveBottom + 0.1 - front], Lip: [front - tip] });
}, SLOW);

test('the cap\'s section draws the catch on one side and the loop on the other, and the seal\'s its lip and base', () => {
  const sheet = drawing();
  const section = sheet.parts[0].views[0];
  for (const [u, v, inside] of [
    [-30, 10, true], [-29, 10, false], [-32.4, 10, true], [-32.7, 10, false],    // the bore and the band, -Y
    [-33.5, 13.6, true], [-33.65, 13.6, false],                                   // the crest
    [-31, 17, true], [-31.1, 17, false],                                          // the RIDGID groove's floor
    [-31, 4, false], [-31.1, 4, true],                                            // the seal groove
    [-32.2, 40, true], [-34, 40, true], [-34.1, 40, false], [-32, 40, false],      // the sleeve and its clamp seat
    [39.5, 2, true], [39.5, 4.5, false], [37.5, 2, false], [32.4, 4, true], [32.6, 4, false], [31.4, 10, true], [31.6, 10, false],  // +Y: the bar, under the clip
  ]) expect([u, v, solid(section, u, v)]).toEqual([u, v, inside]);
  const [profile] = sheet.parts[1].views;
  for (const [u, v, inside] of [[30.7, 4, true], [31.2, 4, false], [29.4, 3.5, true], [28.9, 3.5, false], [30, 3.5, false]]) {
    expect([u, v, solid(profile, u, v)]).toEqual([u, v, inside]);
  }
}, SLOW);

test('the drawings follow the catch and the seal\'s lip', () => {
  const sheet = drawing({ Catch_crest: 4.45, Catch_room: 0.8, Lip_interference: 0.6, Lip_angle: 30 });
  expect(dimensions([sheet.views[0]])).toMatchObject({ 'Catch edge': [14.5] });
  expect(dimensions([sheet.views[0]]).Crest[0]).toBeCloseTo(2 * hoseUnderHook + 8.9, 4);
  expect(dimensions([sheet.parts[0].views[1]]).Lift[0]).toBeCloseTo(0.9, 4);
  expect(dimensions([sheet.parts[1].views[0]])['Lip tip'][0]).toBeCloseTo(dewaltOd(4) - 1.2, 4);
  expect(sheet.parts[1].notes[1]).toBe('The lip slants 30 degrees from the axis, towards the cyclone, and is 0.8 mm thick.');
}, SLOW);

// Three slots put one in the section's plane; the rest are the ranges' ends.
test.each([[{ Slots: 3 }], [{ Slots: 0 }], [{ Inlet_diameter: 60, Sleeve_wall: 4 }], [{ Bore_clearance: 1, Catch_room: 2 }], [{ Lip_angle: 40, Lip_interference: 1 }]])(
  'the drawings compile with closed sections at %j', changes => {
    const sheet = drawing(changes);
    expect(sheet.parts.map(p => p.views.map(v => v.profiles.length))).toEqual([[1, 1, 1], [1, 1]]);
  }, SLOW);
