import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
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
  [{ Thread_bore: 34.5 }, 'The thread bore must leave a wall under the thread.'],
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
  expect(conflict.message).toBe('The thread bore must leave a wall under the thread.');
  // 1.5 mm under the 37.27 mm roots leaves 34.27 mm; a 34.5 mm bore needs the roots 0.6 mm inside the stock end's.
  expect(conflict.fixes).toContainEqual({ input: 'Thread_bore', value: 34.2, change: 'lower' });
  expect(conflict.fixes).toContainEqual({ input: 'Thread_clearance', value: 0.6, change: 'lower' });
});
