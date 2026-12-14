import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
import { compileDrawings } from '../src/components/cad/drawingCompiler';
import { dimensionValue } from '../src/components/cad/drawings';
import { configuredSource, defaults, parseParameters } from '../src/components/cad/parameters';
import { binaryStl } from '../src/components/cad/stl';

const folder = new URL('../public/misc/airlock-plug/', import.meta.url);
const source = readFileSync(new URL('airlock-plug.scad', folder), 'utf8');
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

// The thread table, read from the source so the test follows it.
const PITCH = 5.461;
const table = JSON.parse(source.match(/^THREAD = (\[[\s\S]*?\]);$/m)[1].replace(/\s+/g, ''));
const profile = u => {
  const x = u - PITCH * Math.floor(u / PITCH);
  const k = table.findIndex(([v], i) => i > 0 && v >= x);
  const [u0, r0] = table[k - 1], [u1, r1] = table[k];
  return r0 + (r1 - r0) * (x - u0) / (u1 - u0);
};

// Radii of the outside (largest) and the bore (smallest) at height z.
const radiiAt = (tris, z) => {
  const r = tris.flat().filter(p => Math.abs(p[2] - z) < 1e-4).map(radius);
  return [Math.max(...r), Math.min(...r)];
};

test('the saved STL matches a fresh default compilation', () => {
  const result = render(source);
  try {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
    expect(Buffer.from(binaryStl(result.positions, result.normals)).equals(readFileSync(new URL(metadata.model, folder)))).toBe(true);
  } finally { result.free(); }
});

test('the default plug is one closed solid, 46.5 mm across and 59.84 mm tall, with no overhang past 40 degrees', () => {
  compile({}, result => {
    const tris = triangles(result.positions);
    const edges = new Map();
    const key = p => p.map(n => n.toFixed(4)).join(',');
    for (const t of tris) for (let i = 0; i < 3; i++) {
      const a = key(t[i]), b = key(t[(i + 1) % 3]);
      edges.set(`${a}|${b}`, (edges.get(`${a}|${b}`) ?? 0) + 1);
    }
    for (const [edge, count] of edges) {
      const [a, b] = edge.split('|');
      expect([count, edges.get(`${b}|${a}`)]).toEqual([1, 1]);
    }
    const points = tris.flat();
    for (const c of [0, 1]) {
      expect(Math.min(...points.map(p => p[c]))).toBeCloseTo(-23.25, 4);
      expect(Math.max(...points.map(p => p[c]))).toBeCloseTo(23.25, 4);
    }
    expect(Math.min(...points.map(p => p[2]))).toBe(0);
    expect(Math.max(...points.map(p => p[2]))).toBeCloseTo(38 + 4 * PITCH, 4);
    let volume = 0, steepest = 0;
    for (const [a, b, c] of tris) {
      volume += a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]);
      const n = cross(sub(b, a), sub(c, a)), z = n[2] / Math.hypot(...n);
      // Downward-facing, except the face on the bed.
      if (z < 0 && !(a[2] === 0 && b[2] === 0 && c[2] === 0)) steepest = Math.max(steepest, Math.asin(-z) * 180 / Math.PI);
    }
    // The printed file (360 angle steps) held 26.67 cm³.
    expect(volume / 6000).toBeCloseTo(26.66, 2);
    expect(steepest).toBeGreaterThan(38.5);
    expect(steepest).toBeLessThanOrEqual(40.001);
  });
});

test('the AirLock port has the STEP\'s profile, with the spigot the DWV9000 fit', () => {
  compile({}, result => {
    const tris = triangles(result.positions);
    const t = Math.tan(40 * Math.PI / 180);
    const at = z => radiiAt(tris, z).map(r => Number(r.toFixed(3)));
    expect(at(0)).toEqual([20.85, 17.45]);           // tip chamfer, port bore
    expect(at(0.4 / t)[0]).toBe(21.25);              // the 42.5 mm spigot
    expect(at(15.3)[0]).toBe(21.25);                 // the groove's front flank starts
    expect(at(15.3 + 1.8 / (1.8 / 1.4))[0]).toBe(19.45);  // and reaches the 38.9 mm floor
    expect(at(20.4)[0]).toBe(19.45);
    expect(at(20.4 + 1.8 / t)[0]).toBe(21.25);       // the back flank rises at 40 degrees
    expect(at(32)[0]).toBe(21.25);                   // the seat cone starts
    expect(at(32 + 2 / t)[0]).toBe(23.25);           // to the 46.5 mm flange
    expect(at(34)[1]).toBe(17.45);                   // the bore narrows
    expect(at(34 + 1.45 / t)[1]).toBe(16);           // to 32 mm under the thread
  });
  compile({ Spigot_diameter: 43 }, result => {
    expect(radiiAt(triangles(result.positions), 15.3)[0]).toBeCloseTo(21.5, 4);
  });
});

test.each([
  [{}, 0.75],
  [{ Thread_clearance: 0.25 }, 0.25],
])('with %j the thread is the table less %f mm, left-hand at a 5.461 mm pitch', (changes, clearance) => {
  compile(changes, result => {
    const top = 38 + 4 * PITCH;
    // Rows on the thread, below where the 45 degree lead-in trims it, and
    // not the flange's edge at the thread's foot.
    const points = triangles(result.positions).flat().filter(p => p[2] >= 38 && p[2] < top - 2.5 && radius(p) > 18 && radius(p) < 23);
    expect(points.length).toBeGreaterThan(100000);
    let worst = 0;
    for (const p of points) {
      // Seen from above, a crest drops as the angle grows: left-hand.
      const angle = (Math.atan2(p[1], p[0]) * 180 / Math.PI + 360) % 360;
      worst = Math.max(worst, Math.abs(radius(p) - (profile(p[2] - 38 + angle * PITCH / 360) - clearance)));
    }
    expect(worst).toBeLessThan(0.001);
    const radii = points.map(radius);
    expect(Math.max(...radii)).toBeCloseTo(21.3319 - clearance, 3);
    expect(Math.min(...radii)).toBeCloseTo(19.3856 - clearance, 3);
  });
});

test('the thread length follows the turns, trimmed by a lead-in cone at the top', () => {
  compile({ Thread_turns: 5 }, result => {
    const tris = triangles(result.positions);
    const top = 38 + 5 * PITCH;
    expect(Math.max(...tris.flat().map(p => p[2]))).toBeCloseTo(top, 4);
    // The top face runs from the 32 mm bore to 0.3 mm inside the thread root.
    expect(radiiAt(tris, top).map(r => Number(r.toFixed(3)))).toEqual([Number((19.3856 - 0.75 - 0.3).toFixed(3)), 16]);
  });
});

test('the dimensions panel lists the port and thread sizes', () => {
  compile({}, result => {
    expect(result.echo).toContain('AirLock port: spigot 42.5 mm across, bore 34.9 mm');
    expect(result.echo).toContain('Locking groove: floor 38.9 mm across; front flank from 15.3 to 16.7 mm from the tip, floor to 20.4 mm');
    expect(result.echo).toContain('Seat: the DWV9000 stops at 32 mm from the tip; flange 46.5 mm across, top face at 38 mm');
    expect(result.echo).toContain('Hose thread: left-hand, 5.461 mm pitch, 21.84 mm long (4 turns)');
    expect(result.echo).toContain("Thread crests 41.16 mm and roots 37.27 mm across, 0.75 mm inside the stock end's thread; bore 32 mm");
    expect(result.echo).toContain('Overall length 59.84 mm');
  });
});

test.each([
  [{ Spigot_diameter: 38.9 }, 'The spigot must be wider than the groove floor.'],
  [{ Port_bore: 36 }, 'The port bore must leave a wall under the groove.'],
  [{ Thread_bore: 34.5 }, 'The thread bore must leave a wall under the thread and its lead-in.'],
  [{ Port_bore: 31 }, "The thread bore can't be wider than the port bore."],
  [{ Spigot_diameter: 47 }, 'The flange must be wider than the spigot.'],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test('a bore too wide for the thread wall names the bore and the clearance as fixes', async () => {
  const values = { ...defaults(schema), Thread_bore: 34.5 };
  const [conflict, ...rest] = await analyzeConflicts(configured({ Thread_bore: 34.5 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(rest).toEqual([]);
  expect(conflict.message).toBe('The thread bore must leave a wall under the thread and its lead-in.');
  // The lead-in cuts 0.3 mm inside the 37.27 mm roots, to 36.67 mm, and 1.5 mm under that leaves 33.67 mm.
  // A 34.5 mm bore needs the lead-in at 37.5 mm, so the roots 0.34 mm inside the stock end's.
  expect(conflict.fixes).toContainEqual({ input: 'Thread_bore', value: 33.6, change: 'lower' });
  expect(conflict.fixes).toContainEqual({ input: 'Thread_clearance', value: 0.3, change: 'lower' });
});

// Drawings take about two seconds each to compile.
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
    values.forEach((value, i) => expect(actual[label][i]).toBeCloseTo(value, 4));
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
const crest = Math.max(...table.map(([, r]) => r)), root = Math.min(...table.map(([, r]) => r));
const crestU = table.find(([, r]) => r === crest)[0];

test('the drawings have the assembly views and a part sheet of three sections through the axis', () => {
  const sheet = drawing();
  expect(sheet.views.map(v => [v.id, v.title])).toEqual([['front', 'Front'], ['top', 'Top / thread end'], ['right', 'Right / roots dashed']]);
  expectDimensions(sheet.views, { Overall: [38 + 4 * PITCH], 'Flange top': [38], Flange: [46.5],
    'Thread crests': [2 * (crest - 0.75)], 'Thread bore': [32], 'Thread roots': [2 * (root - 0.75)] });
  expect(sheet.views[2].guides).toHaveLength(2);
  // The flange top is one flat ring, so no line crosses it: the slices inside stay hidden.
  const flangeRing = sheet.views[1].lines.filter(([x1, y1, x2, y2]) => {
    const r1 = Math.hypot(x1, y1), r2 = Math.hypot(x2, y2);
    return Math.min(r1, r2) > crest - 0.75 - 0.001 && Math.abs(r1 - r2) > 0.001;
  });
  expect(flangeRing).toEqual([]);
  expect(sheet.parts.map(p => [p.id, p.title, p.quantity])).toEqual([['plug', 'AirLock plug', 1]]);
  const [plug] = sheet.parts;
  expect(plug.views.map(v => [v.title, Boolean(v.section)])).toEqual([['A-A / Section through the axis', true],
    ['B / AirLock locking groove', true], ['C / One pitch of hose thread', true]]);
  expectDimensions([plug.views[0]], { Groove: [15.3], 'Floor end': [20.4], Seat: [32], 'Flange top': [38], Thread: [4 * PITCH],
    'Bore step': [34], Overall: [38 + 4 * PITCH], Spigot: [42.5], 'Groove floor': [38.9], 'Port bore': [34.9],
    'Thread bore': [32], 'Thread crests': [2 * (crest - 0.75)] });
  expectDimensions([plug.views[1]], { 'Front flank': [1.4], Floor: [3.7], 'Back flank': [1.8 / Math.tan(40 * Math.PI / 180)], 'Groove depth': [1.8] });
  expectDimensions([plug.views[2]], { Pitch: [PITCH], '39° flank': [2.8155 - 0.5001], 'Thread depth': [crest - root] });
  expect(plug.notes.slice(0, 2)).toEqual(['Hose thread: left-hand, 5.461 mm pitch, crests 41.16 mm and roots 37.27 mm across.',
    'The thread is 0.75 mm inside the profile measured from the bore of RIDGID\'s 1-1/4" camlock adapter ring (THREAD in the source).']);
}, SLOW);

test('the section draws the port\'s profile and the thread\'s, the left half\'s half a pitch from the right\'s', () => {
  const [section] = drawing().parts[0].views;
  // Port: spigot, groove floor and bore.
  for (const [u, v, inside] of [[21.2, 10, true], [21.3, 10, false], [19.4, 18, true], [19.5, 18, false],
    [17.5, 10, true], [17.4, 10, false], [-21.2, 10, true], [-19.5, 18, false]]) expect(solid(section, u, v)).toBe(inside);
  // Thread, clear of the lead-in: the right half is at 0 degrees, the left at 180.
  for (let z = 38.3; z < 38 + 4 * PITCH - 2.5; z += 0.37) {
    const right = profile(z - 38) - 0.75, left = profile(z - 38 + PITCH / 2) - 0.75;
    expect([solid(section, right - 0.03, z), solid(section, right + 0.03, z)]).toEqual([true, false]);
    expect([solid(section, -left + 0.03, z), solid(section, -left - 0.03, z)]).toEqual([true, false]);
  }
}, SLOW);

// Settings whose sections once came out open, where the section plane met
// a tiny cut segment near the slices' middle vertices.
test.each([[3.25, 0.75], [7.25, 0.75], [7.25, 0], [2.25, 0.25], [2.25, 1.5], [3.25, 1.5]])(
  'the drawings compile at %p turns and %p mm clearance', (turns, clearance) => {
    const sheet = drawing({ Thread_turns: turns, Thread_clearance: clearance });
    expect(sheet.parts[0].views.map(v => v.profiles.length)).toEqual([1, 1, 1]);
  }, SLOW);

test.each([[2], [8]])('with %p turns the enlarged pitch stays clear of the lead-in', turns => {
  const top = 38 + turns * PITCH, leadIn = crest - (root - 0.3);
  const detail = drawing({ Thread_turns: turns }).parts[0].views[2];
  const pitch = detail.dimensions.find(d => d.label === 'Pitch');
  expect(pitch.a[2]).toBeGreaterThan(38);
  expect(pitch.b[2]).toBeLessThanOrEqual(top - leadIn);
  // The crop holds the pitch and stays above the flange, which its right edge would cut.
  expect(detail.bounds[1]).toBeGreaterThan(38);
  expect(detail.bounds[1]).toBeLessThan(pitch.a[2]);
  expect(detail.bounds[3]).toBeGreaterThan(pitch.b[2]);
  expect(pitch.b[2] - pitch.a[2]).toBeCloseTo(PITCH, 6);
  const pitches = (pitch.a[2] - 38 - crestU) / PITCH;
  expect(pitches).toBeCloseTo(Math.round(pitches), 6);
}, SLOW);

test('the drawings follow the spigot and the thread clearance', () => {
  const sheet = drawing({ Spigot_diameter: 43, Thread_clearance: 0.25 });
  const [section, groove] = sheet.parts[0].views;
  expect(dimensions([section]).Spigot).toEqual([43]);
  expect(dimensions([section])['Thread crests'][0]).toBeCloseTo(2 * (crest - 0.25), 4);
  expect(dimensions([groove])['Groove depth'][0]).toBeCloseTo(2.05, 6);
  expect(dimensions([sheet.views[2]])['Thread roots'][0]).toBeCloseTo(2 * (root - 0.25), 4);
  expect(sheet.parts[0].notes[0]).toContain('crests 42.16 mm and roots 38.27 mm across.');
  expect(sheet.parts[0].notes[1]).toContain('The thread is 0.25 mm inside');
}, SLOW);
