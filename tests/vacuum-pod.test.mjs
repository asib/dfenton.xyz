import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import { parameters, render } from 'openrscad-engine/node';
import { analyzeConflicts, conflictInputs } from '../src/components/cad/conflicts';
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

test('the hole through the pod is in the front half, opposite the port in the back face', () => {
  compile({ View: 'pod' }, result => {
    // A 6 mm hole on the front of a 43 mm channel ring, so 21.5 mm in front
    // of the middle, running from face to face: its wall below and above the
    // duct, which runs across the pod 14.7 mm up.
    const wall = y => vertices(result.positions).filter(([x, py, z]) =>
      Math.abs(Math.hypot(x, py - y) - 3) < 0.05 && ((z > 6 && z < 10) || (z > 19 && z < 23)));
    expect(wall(-21.5).length).toBeGreaterThan(0);
    expect(wall(21.5).length).toBe(0);
  });
});

test('the top cord goes round the whole face, or round the front half', () => {
  const topCord = '#474c55';
  compile({}, result => {
    expect(extent(pieceVertices(result, topCord), 1).map(y => +y.toFixed(1))).toEqual([-33.7, 33.7]);
  });
  compile({ Top_cord: 'half' }, result => {
    expect(result.ok).toBe(true);
    expect(extent(pieceVertices(result, topCord), 1).map(y => +y.toFixed(1))).toEqual([-33.7, 3.2]);
  });
});

test('the build notes give both cord lengths and what each seal holds', () => {
  compile({}, result => {
    expect(result.echo).toContain('Seals: cut two 197 mm lengths of 6.35 mm foam cord, one for each face');
    expect(result.echo).toContain('To seal round just the front half of the top face, across its middle, cut a 136 mm length instead.');
    expect(result.echo).toContain('each face pulls on 27.2 cm2 inside its seal, 27 N for every 0.1 bar of vacuum. The work must cover the top seal, at least 52.4 x 67.4 mm');
    expect(result.echo).toContain('the work must cover at least 52.4 x 36.9 mm, from 3.2 mm behind the middle to 33.7 mm in front of it.');
  });
});

test('without the cross groove the pod still compiles, and a narrower pod fits', () => {
  compile({ Cross_groove: false, Pod_width: 50 }, result => {
    expect(result.ok && !result.warnings && !result.geom_errors).toBe(true);
  });
});

test.each([
  [{ Groove_width: 7 }, "The grooves must be no wider than the cord, or the cord won't grip them."],
  [{ Groove_depth: 3 }, "The grooves must be at least half the cord's diameter deep to hold it."],
  [{ Groove_depth: 6 }, 'The cord must stand at least 0.5 mm proud of each face to seal.'],
  [{ Pod_width: 50 }, "There's no room for the cross groove to bend into the side grooves."],
  [{ Pod_width: 70 }, "There's no room for the top face's channels inside the grooves round each half."],
  [{ Pod_thickness: 20 }, 'The pod is too thin for the port to run in between its two faces'],
  [{ Hole_diameter: 15 }, 'The hole must stay 1 mm clear of the grooves.'],
  [{ View: 'platform', Stop_height: 3 }, 'The stops must stand at least 1 mm taller than the bottom cord stands proud'],
  [{ View: 'platform', Pitches_x: 0 }, 'The dogs need at least one hole pitch between them.'],
])('rejects %j', (changes, message) => {
  compile(changes, result => {
    expect(result.ok).toBe(false);
    expect(result.error).toContain(message);
  });
});

test('a pod too narrow for a channel round each half names a wider pod, narrower channels and no cross groove as fixes', async () => {
  const values = { ...defaults(schema), Pod_width: 70 };
  const [conflict, ...rest] = await analyzeConflicts(configured({ Pod_width: 70 }), conflictInputs(schema, values), render, { precision: 0.1 });
  expect(rest).toEqual([]);
  expect(conflict.message).toContain("There's no room for the top face's channels inside the grooves round each half.");
  expect(conflict.fixes).toContainEqual({ input: 'Cross_groove', value: false, change: 'set' });
  expect(conflict.fixes).toContainEqual({ input: 'Pod_width', value: 74, change: 'raise' });
  expect(conflict.fixes.map(fix => fix.input)).toEqual(expect.arrayContaining(['Channel_width', 'Channel_land', 'Rim_width', 'Groove_width']));
});
