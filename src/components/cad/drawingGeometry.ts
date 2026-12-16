import { dot, project, type Point, type DrawingView, type ProjectedView, type Segment } from './drawings';

export interface DrawingMesh {
  positions: Float32Array; normals: Float32Array; groups: { start: number; count: number }[];
}
// A smooth edge lies between two facets of one curved surface. It is drawn
// only in views where it outlines that surface.
// An edge's facets are indices into the mesh's triangles.
interface Edge { a: Point; b: Point; normals: Point[]; facets: number[]; smooth?: boolean }
type Triangle = [Point, Point, Point];
const cross2 = (a: Point, b: Point, c: Point) => (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
const at = (values: Float32Array, offset: number): Point => [values[offset], values[offset + 1], values[offset + 2]];

// Facets that meet at 25° or more, as at the 3D viewer's edges, meet at a
// crease, which every view draws. Facets closer than that are taken as parts
// of one curved surface, such as a cylinder's sides. Coplanar facets, such as
// the two triangles of a rectangle, meet at no edge at all.
const creaseDot = Math.cos(25 * Math.PI / 180);
const coplanarDot = 1 - 1e-7;

// When finding edges, a point closer than this to one already kept as a
// distinct point counts as that point. A drawing can't show anything smaller,
// and solids that overlap can leave steps about that size: a straight length
// of channel run 0.1 mm into a faceted bend stands about 0.01 mm proud of the
// bend's facets, and each side of the step would otherwise be drawn as a
// crease.
const weld = 0.02;

// Numbers the points of one part. A point within the weld distance of a
// point numbered before it as new takes that point's number, so points in a
// chain less than the weld apart can still get different numbers, depending
// on the order they come in.
function welder() {
  const exact = new Map<string, number>(), cells = new Map<number, number[]>(), points: Point[] = [];
  const cell = (x: number, y: number, z: number) => (x * 73856093) ^ (y * 19349663) ^ (z * 83492791);
  return (p: Point) => {
    const exactKey = p.join(',');
    const known = exact.get(exactKey);
    if (known !== undefined) return known;
    // Cells are twice the weld distance across, so a point within the weld
    // distance is in this point's cell or, on each axis, the neighbouring
    // cell on the nearer side.
    const scaled = p.map(n => n / (2 * weld)), base = scaled.map(Math.floor);
    const near = scaled.map((n, i) => n - base[i] < 0.5 ? -1 : 1);
    let id: number | undefined;
    search: for (let i = 0; i < 8; i++) {
      const bucket = cells.get(cell(base[0] + (i & 1 ? near[0] : 0), base[1] + (i & 2 ? near[1] : 0), base[2] + (i & 4 ? near[2] : 0)));
      if (bucket) for (const other of bucket) {
        const q = points[other];
        if (Math.hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2]) < weld) { id = other; break search; }
      }
    }
    if (id === undefined) {
      id = points.length;
      points.push(p);
      const home = cell(base[0], base[1], base[2]);
      const bucket = cells.get(home);
      if (bucket) bucket.push(id);
      else cells.set(home, [id]);
    }
    exact.set(exactKey, id);
    return id;
  };
}

// A mesh's edges don't depend on the view, and a sheet draws each mesh from
// several, so they're kept for each mesh object while it lasts. Whether a
// smooth edge outlines its surface does depend on the view, so that's left
// to projectDrawing.
const edgeCache = new WeakMap<DrawingMesh, { edges: Edge[]; triangles: Triangle[] }>();

function meshEdges(mesh: DrawingMesh): { edges: Edge[]; triangles: Triangle[] } {
  const cached = edgeCache.get(mesh);
  if (cached) return cached;
  const edges: Edge[] = [], triangles: Triangle[] = [];
  // Extract per physical part, retaining real assembly seams. A unioned STL
  // would erase touching part boundaries; triangle diagonals are not edges.
  for (const group of mesh.groups) {
    const map = new Map<number, Edge>(), point = welder();
    for (let offset = group.start * 3; offset < (group.start + group.count) * 3; offset += 9) {
      const vertices: Triangle = [at(mesh.positions, offset), at(mesh.positions, offset + 3), at(mesh.positions, offset + 6)];
      triangles.push(vertices);
      // A facet with two points welded together is a sliver with no edges of
      // its own: the facets either side of it meet at its edges instead.
      const ids = vertices.map(point);
      if (ids[0] === ids[1] || ids[1] === ids[2] || ids[2] === ids[0]) continue;
      const normal = at(mesh.normals, offset);
      for (let i = 0; i < 3; i++) {
        const a = ids[i], b = ids[(i + 1) % 3];
        // Each edge keeps the end points of the first facet found with it.
        // Another of its facets can lie up to the weld distance off that
        // line, so its own facets never hide it (see projectDrawing).
        const edgeKey = Math.min(a, b) * 2 ** 26 + Math.max(a, b);
        const existing = map.get(edgeKey);
        if (existing) { existing.normals.push(normal); existing.facets.push(triangles.length - 1); }
        else map.set(edgeKey, { a: vertices[i], b: vertices[(i + 1) % 3], normals: [normal], facets: [triangles.length - 1] });
      }
    }
    // An edge of only one facet, such as a seam where the part's color
    // changes, is always drawn.
    for (const edge of map.values()) {
      const [first, ...others] = edge.normals;
      if (!others.length || others.some(normal => dot(normal, first) < creaseDot)) edges.push(edge);
      else if (others.some(normal => dot(normal, first) < coplanarDot)) edges.push({ ...edge, smooth: true });
    }
  }
  edgeCache.set(mesh, { edges, triangles });
  return { edges, triangles };
}

// A curved surface's outline in a view runs along the smooth edges where it
// turns away from the viewer: one facet faces the camera and the other
// doesn't. A facet seen edge on faces neither way, and counts as turned away.
function outlines(edge: Edge, toward: Point) {
  let facing = false, away = false;
  for (const normal of edge.normals) {
    if (dot(normal, toward) > 1e-6) facing = true;
    else away = true;
  }
  return facing && away;
}

// Clip an edge's t interval to a linear inequality f(t) >= limit.
function clip(range: [number, number], start: number, end: number, limit: number) {
  const delta = end - start;
  if (Math.abs(delta) < 1e-12) return start >= limit;
  const t = (limit - start) / delta;
  if (delta > 0) range[0] = Math.max(range[0], t);
  else range[1] = Math.min(range[1], t);
  return range[1] - range[0] > 1e-8;
}

// Orthographic occlusion is linear along an edge: clip to the projected
// triangle, then to the portion behind its plane. No pixel/depth-buffer reads.
function hiddenInterval(a: Point, b: Point, triangle: Triangle): [number, number] | null {
  const [p, q, r] = triangle, area = cross2(p, q, r);
  if (Math.abs(area) < 1e-9) return null;
  if (Math.max(a[0], b[0]) < Math.min(p[0], q[0], r[0]) || Math.min(a[0], b[0]) > Math.max(p[0], q[0], r[0]) ||
      Math.max(a[1], b[1]) < Math.min(p[1], q[1], r[1]) || Math.min(a[1], b[1]) > Math.max(p[1], q[1], r[1])) return null;
  const weights = (v: Point): Point => [cross2(q, r, v) / area, cross2(r, p, v) / area, cross2(p, q, v) / area];
  const wa = weights(a), wb = weights(b), range: [number, number] = [0, 1];
  for (let i = 0; i < 3; i++) if (!clip(range, wa[i], wb[i], -1e-9)) return null;
  const depths: Point = [p[2], q[2], r[2]];
  // Coincident surfaces and an edge's own faces must not hide that edge.
  if (!clip(range, dot(wa, depths) - a[2], dot(wb, depths) - b[2], 0.0001)) return null;
  return range;
}

// Whether hidden intervals leave no gap of an edge that it would draw.
function hiddenWhole(intervals: [number, number][]) {
  let cursor = 0;
  for (const [start, end] of [...intervals].sort((x, y) => x[0] - y[0])) {
    if (start - cursor >= 1e-7) return false;
    cursor = Math.max(cursor, end);
  }
  return 1 - cursor < 1e-7;
}

export function projectDrawing(mesh: DrawingMesh, view: DrawingView): ProjectedView {
  const { edges, triangles } = meshEdges(mesh);
  const projected = triangles.map(triangle => triangle.map(p => project(p, view.axes)) as Triangle);
  const bounds: ProjectedView['bounds'] = [Infinity, Infinity, -Infinity, -Infinity];
  for (const triangle of projected) for (const p of triangle) {
    bounds[0] = Math.min(bounds[0], p[0]); bounds[1] = Math.min(bounds[1], p[1]);
    bounds[2] = Math.max(bounds[2], p[0]); bounds[3] = Math.max(bounds[3], p[1]);
  }
  if (!bounds.every(Number.isFinite)) throw new Error('Drawing geometry is empty.');
  // Bin the projected triangles by their bounding boxes in a grid over the
  // view, so each edge tests only the triangles whose boxes can reach its own:
  // the same triangles hiddenInterval's box test would keep, without visiting
  // every triangle for every edge. A box touching a cell's boundary is in both
  // cells, so boxes that touch still meet in one. Triangles seen edge on, such
  // as every horizontal face in a side view, hide nothing (hiddenInterval
  // skips them too), so they stay out of the grid.
  const cells = Math.max(1, Math.min(256, Math.ceil(Math.sqrt(projected.length) / 2)));
  const sizeX = (bounds[2] - bounds[0]) / cells || 1, sizeY = (bounds[3] - bounds[1]) / cells || 1;
  const cellX = (x: number) => Math.min(cells - 1, Math.max(0, Math.floor((x - bounds[0]) / sizeX)));
  const cellY = (y: number) => Math.min(cells - 1, Math.max(0, Math.floor((y - bounds[1]) / sizeY)));
  // The largest triangles also go in a grid of their own. An edge behind a
  // big face, such as a part's far side seen end on, is usually hidden whole
  // by a few of them, and then it draws nothing, so it needn't meet the rest.
  const area = projected.map(([p, q, r]) => Math.abs(cross2(p, q, r)));
  // A loop, not Math.max(...area): a large mesh's areas, one argument each,
  // overflow the stack.
  let largest = 0;
  for (const value of area) if (value > largest) largest = value;
  const grid: number[][] = Array.from({ length: cells * cells }, () => []);
  const large: number[][] = Array.from({ length: cells * cells }, () => []);
  projected.forEach(([p, q, r], index) => {
    if (area[index] < 1e-9) return;
    for (let i = cellX(Math.min(p[0], q[0], r[0])); i <= cellX(Math.max(p[0], q[0], r[0])); i++) {
      for (let j = cellY(Math.min(p[1], q[1], r[1])); j <= cellY(Math.max(p[1], q[1], r[1])); j++) {
        grid[i * cells + j].push(index);
        if (area[index] >= largest / 50) large[i * cells + j].push(index);
      }
    }
  });
  const seen = new Int32Array(projected.length).fill(-1);
  const unique = new Map<string, Segment>();
  let pass = 0;
  edges.forEach(edge => {
    if (edge.smooth && !outlines(edge, view.axes[2])) return;
    const a = project(edge.a, view.axes), b = project(edge.b, view.axes);
    if (Math.hypot(b[0] - a[0], b[1] - a[1]) < 0.0001) return;
    const near = (bins: number[][]) => {
      const found: number[] = [];
      pass++;
      // An edge's own facets never hide it.
      for (const index of edge.facets) seen[index] = pass;
      for (let i = cellX(Math.min(a[0], b[0])); i <= cellX(Math.max(a[0], b[0])); i++) {
        for (let j = cellY(Math.min(a[1], b[1])); j <= cellY(Math.max(a[1], b[1])); j++) {
          for (const index of bins[i * cells + j]) if (seen[index] !== pass) { seen[index] = pass; found.push(index); }
        }
      }
      return found;
    };
    const occluded = near(large).map(index => hiddenInterval(a, b, projected[index]))
      .filter((range): range is [number, number] => range !== null);
    if (occluded.length && hiddenWhole(occluded)) return;
    const candidates = near(grid);
    // In mesh order, as before, so that equal starts sort the same way.
    candidates.sort((x, y) => x - y);
    const hidden = candidates.map(index => hiddenInterval(a, b, projected[index]))
      .filter((range): range is [number, number] => range !== null).sort((x, y) => x[0] - y[0]);
    const add = (start: number, end: number) => {
      if (end - start < 1e-7) return;
      const xy = (t: number): [number, number] => [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])];
      const p = xy(start), q = xy(end);
      const segmentKey = [p.map(n => n.toFixed(4)).join(','), q.map(n => n.toFixed(4)).join(',')].sort().join('|');
      unique.set(segmentKey, [...p, ...q]);
    };
    let cursor = 0;
    for (const [start, end] of hidden) { add(cursor, start); cursor = Math.max(cursor, end); }
    add(cursor, 1);
  });
  return { ...view, bounds, lines: [...unique.values()] };
}
