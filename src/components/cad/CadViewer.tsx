import { useCallback, useEffect, useMemo, useRef, useState, type ChangeEvent, type CSSProperties, type KeyboardEvent, type MouseEvent } from 'react';
import { BufferAttribute, BufferGeometry } from 'three';
import { STLLoader } from 'three/addons/loaders/STLLoader.js';
import type { CadEntry, PartColor } from '../../misc';
import { createScene, maxSections, type HandleDrag, type PartAppearances, type PickedFace, type RenderMode } from './scene';
import { axisName, defaultPlanes, depthRange, facePlane, planeAxes, planeNames, sectionDepth, sectionFrame, sectionPlane, startSection, withDepth, type DefaultPlane, type SectionState, type Vec3 } from './section';
import ParametricControls, { type LocalModel } from './ParametricControls';
import PrintProjectLinks from './PrintProjectLinks';
import { coloredGeometry, geometryPieces, parseDisplayMesh, parsePieceLabels, visiblePartColors, type DisplayMesh } from './displayMesh';
import type { CompiledModel } from './compiler.worker';
import CutListTable from './CutListTable';
import { bodyParts, fileParts, stlMesh, type FileParts, type Mesh } from './fileParts';
import { inches } from './cutList';
import { measure, type Measurable, type MeasureRow } from './measure';
import SheetLayoutTable from './SheetLayoutTable';
import type { CutListOutput } from './cutList';
import { useFullscreen } from './useFullscreen';
import { viewKeys } from './viewCube';
import DrawingSheets from './DrawingSheets';
import type { DrawingOutput } from './drawings';
import { emptyWorksheets, type CutListDraft, type DraftUpdate, type SheetLayoutDraft, type WorksheetDrafts } from './worksheets';
import './cad.css';

type Viewer = ReturnType<typeof createScene>;
const tuple = (vector: { x: number; y: number; z: number }): Vec3 => [vector.x, vector.y, vector.z];

// A number field that keeps what's typed until it loses focus, applying it whenever it parses.
function DraftNumber({ label, value, step, unit, onValue }: { label: string; value: number; step: number; unit: string; onValue: (value: number) => void }) {
  const [draft, setDraft] = useState<string | null>(null);
  return <label className="cad-section-number">{label}
    <span><input type="number" step={step} value={draft ?? String(value)}
      onChange={(event) => {
        setDraft(event.target.value);
        const next = Number(event.target.value);
        if (event.target.value.trim() && Number.isFinite(next)) onValue(next);
      }}
      onBlur={() => { setDraft(null); }} /> {unit}</span>
  </label>;
}

// The projection is a viewing preference, kept in this browser for every model and visit.
// Blocked storage (private windows, site data off) just means it lasts for the page.
const projectionKey = 'cad-projection';
function savedPerspective() {
  try { return window.localStorage.getItem(projectionKey) === 'perspective'; } catch { return false; }
}
function savePerspective(perspective: boolean) {
  try {
    if (perspective) window.localStorage.setItem(projectionKey, 'perspective');
    else window.localStorage.removeItem(projectionKey);
  } catch { /* It still applies until the page is left. */ }
}

// What a visitor's file's parts are, for the legend.
const partsHints: Record<FileParts['from'], string> = {
  color: 'Each color in this file is a part, numbered in file order.',
  solid: 'Each separate solid in this file is a part, numbered in file order.',
  listed: 'Each solid this file lists is a part, by the name it gives, or else numbered in file order.',
  body: 'Each body in this STEP file is a part, by the name it gives, or else numbered in file order. Copies of a body, alike in name and color, are one part with a piece each.',
};

// A model's geometry and the parts its legend lists. The site's models name their parts; a
// visitor's file (`generic`) gets numbered ones when it has several colors or solids.
function modelGeometry(display: DisplayMesh | undefined, stl: ArrayBuffer | undefined, palette: PartColor[] | undefined, generic: boolean) {
  if (generic) {
    const mesh = stl && new STLLoader().parse(stl);
    const found = fileParts(display, mesh && stlMesh(mesh));
    if (found) return { geometry: coloredGeometry(found.display, found.parts), parts: found.parts, from: found.from };
    if (mesh && !display) return { geometry: mesh, parts: undefined, from: undefined };
  }
  if (display) return { geometry: coloredGeometry(display, palette), parts: palette && visiblePartColors(display, palette), from: undefined };
  if (!stl) throw new Error('The model has no geometry.');
  return { geometry: new STLLoader().parse(stl), parts: palette, from: undefined };
}

// A STEP file's geometry, its bodies listed as parts when it has several. Copies, so scaling
// the geometry (for an inch file) leaves the file's mesh as it was.
function stepGeometry(mesh: Mesh) {
  const found = bodyParts(mesh);
  if (found) return { geometry: coloredGeometry(found.display, found.parts), parts: found.parts, from: found.from };
  const geometry = new BufferGeometry();
  geometry.setAttribute('position', new BufferAttribute(mesh.positions.slice(), 3));
  geometry.setAttribute('normal', new BufferAttribute(mesh.normals.slice(), 3));
  if (mesh.faces) geometry.userData.brepFaces = mesh.faces;
  return { geometry, parts: undefined, from: undefined };
}

// `downloads` offers the model and source files; the model viewer turns it off for visitors' own
// files. `local` is a visitor's SCAD file, compiled already, which opens without a request;
// `step` is a visitor's STEP file, read already, its triangles grouped by body.
// `fileUnits` are a visitor's file's units: an inch file is scaled to the scene's millimetres,
// and lengths show in its units first. Site models give their units in the customizer instead.
// `genericParts` numbers a visitor's file's colors or solids as parts, for the legend.
export default function CadViewer({ entry, local, step, fileUnits, genericParts = false, downloads = true }: {
  entry: CadEntry & { href: string }; local?: LocalModel; step?: Mesh; fileUnits?: 'mm' | 'inches'; genericParts?: boolean; downloads?: boolean;
}) {
  const host = useRef<HTMLDivElement>(null);
  const { workspace, toggleButton, fullscreen, enter, leave } = useFullscreen();
  // Fullscreen fits everything on the screen at once, so the controls can be hidden to give
  // the model all of it.
  const [controlsHidden, setControlsHidden] = useState(false);
  const [legendOpen, setLegendOpen] = useState(true);
  const [parametersOpen, setParametersOpen] = useState(true);
  const [viewer, setViewer] = useState<Viewer | null>(null);
  const [status, setStatus] = useState('Loading model…');
  const [mode, setMode] = useState<RenderMode>('edges');
  // Orthographic, as Onshape shows models, unless Perspective is ticked; Reset view keeps it.
  const [perspective, setPerspective] = useState(savedPerspective);
  // The section view (section.ts): up to `maxSections` planes cutting at once, none when off,
  // each with its own manipulator and row of controls, as in Onshape. The active plane is the
  // one the keys act on: 1–3 choose it, and using a plane's row or manipulator makes it active.
  // Shift+X brings back the last planes. `picking` is the plane waiting for a click on a face to
  // section through. `excluded` parts and pieces are left whole.
  const [sections, setSections] = useState<SectionState[]>([]);
  const [active, setActive] = useState(0);
  const [excluded, setExcluded] = useState<string[]>([]);
  const [picking, setPicking] = useState<number | null>(null);
  const lastSections = useRef<{ sections: SectionState[]; active: number } | null>(null);
  const setPlane = (plane: number, update: SectionState | ((current: SectionState) => SectionState)) => {
    setSections(list => list.map((item, index) => index === plane ? typeof update === 'function' ? update(item) : update : item));
  };
  const [, setRevision] = useState(0);
  const [cutList, setCutList] = useState<CutListOutput>({ text: '', stale: true });
  const [drawings, setDrawings] = useState<DrawingOutput>({ stale: true });
  // Worksheet settings live here so saved configurations and share links can carry them.
  const [worksheets, setWorksheets] = useState<WorksheetDrafts>(emptyWorksheets);
  const onSheetLayout = useCallback<DraftUpdate<SheetLayoutDraft>>((update) => {
    setWorksheets((previous) => ({ ...previous, sheetLayout: update(previous.sheetLayout) }));
  }, []);
  const onCutList = useCallback<DraftUpdate<CutListDraft>>((update) => {
    setWorksheets((previous) => ({ ...previous, cutList: update(previous.cutList) }));
  }, []);
  // View-only part appearance survives regeneration and theme changes; it never changes downloads.
  const [appearances, setAppearances] = useState<PartAppearances>({});
  // Selected legend part IDs and piece keys; clicking toggles them, as in Onshape.
  const [selected, setSelected] = useState<string[]>([]);
  // The piece or part under the pointer in the 3D view, mirrored in the legend.
  const [canvasHover, setCanvasHover] = useState<string | null>(null);
  const [pieces, setPieces] = useState<{ key: string; part: string }[]>([]);
  const modelUrl = `${entry.href}${entry.model}`;
  const displayUrl = entry.displayModel ? `${entry.href}${entry.displayModel}` : undefined;
  const palette = entry.customizer?.parts;
  const camera = entry.camera;
  const units = fileUnits ?? entry.customizer?.units ?? 'mm';
  const scale = fileUnits === 'inches' ? 25.4 : 1;
  // A local file's latest model, so a change of units rebuilds the scene from current settings.
  const latestModel = useRef(local?.model);
  const [visibleParts, setVisibleParts] = useState(palette);
  // What a visitor's file's generic parts are.
  const [partsFrom, setPartsFrom] = useState<FileParts['from']>();
  const hasParameters = !!(entry.customizer && entry.source);
  const hasLegend = !!visibleParts?.length;
  const hasPanels = hasLegend || hasParameters;
  const viewCutList = (headingId: string) => {
    void leave().then(() => {
      requestAnimationFrame(() => {
        const heading = document.getElementById(headingId);
        heading?.scrollIntoView({ block: 'start' });
        if (heading) { heading.tabIndex = -1; heading.focus({ preventScroll: true }); }
      });
    });
  };

  useEffect(() => {
    const element = host.current;
    if (!element) return;
    const controller = new AbortController();
    let active: Viewer | null = null;
    const lost = () => { setStatus(`The 3D view was interrupted. ${downloads ? 'Reload the page to restore it, or download the model below.' : 'Open the file again to restore it.'}`); };
    const load = async () => {
      try {
        // Start with saved colored triangles when provided, so cold loads don't
        // show a monochrome STL while the parametric engine initializes.
        let display: DisplayMesh | undefined, stl: ArrayBuffer | undefined;
        const model = local && (latestModel.current ?? local.model);
        if (model) ({ display, stl } = model);
        else if (!step) {
          const response = await fetch(displayUrl ?? modelUrl, { signal: controller.signal });
          if (!response.ok) throw new Error('Model request failed.');
          if (displayUrl) display = parseDisplayMesh(await response.json());
          else stl = await response.arrayBuffer();
        }
        const { geometry, parts, from } = step ? stepGeometry(step) : modelGeometry(display, stl, palette, genericParts);
        if (scale !== 1) geometry.scale(scale, scale, scale);
        if (controller.signal.aborted) { geometry.dispose(); return; }
        setVisibleParts(parts);
        setPartsFrom(from);
        setPieces(geometryPieces(geometry));
        try {
          active = createScene(element, geometry, camera, (key, face) => { pick.current(key, face); }, setCanvasHover, (drag) => { onHandle.current(drag); });
        } catch (error) {
          geometry.dispose();
          throw error;
        }
        element.querySelector('canvas')?.addEventListener('webglcontextlost', lost);
        setViewer(active);
        setStatus('');
      } catch {
        if (!controller.signal.aborted) {
          setStatus(downloads ? 'The 3D view could not load. You can still download the model below.' : 'The 3D view could not load this file.');
        }
      }
    };
    void load();
    return () => {
      controller.abort();
      element.querySelector('canvas')?.removeEventListener('webglcontextlost', lost);
      active?.dispose();
    };
  }, [local, step, modelUrl, displayUrl, palette, genericParts, camera, downloads, scale]);

  // Each plane's manipulator sits at its point, its arrow toward the removed side; they hide
  // while a face is being picked.
  useEffect(() => {
    viewer?.setSettings({
      mode, perspective, sections: sections.map(sectionPlane), excluded,
      handles: picking !== null ? [] : sections.map(item => ({ point: item.point, arrow: sectionPlane(item).normal, axes: sectionFrame(item).axes })),
    });
    if (sections.length) lastSections.current = { sections, active };
  }, [viewer, mode, perspective, sections, active, excluded, picking]);
  // A change of units rescales the model, so the section moves with it.
  const sectionScale = useRef(scale);
  useEffect(() => {
    const ratio = scale / sectionScale.current;
    sectionScale.current = scale;
    if (ratio === 1) return;
    const times = (point: Vec3): Vec3 => [point[0] * ratio, point[1] * ratio, point[2] * ratio];
    const rescale = (current: SectionState) => ({
      ...current, point: times(current.point),
      reference: { ...current.reference, offset: current.reference.offset * ratio, anchor: current.reference.anchor && times(current.reference.anchor) },
    });
    if (lastSections.current) lastSections.current = { ...lastSections.current, sections: lastSections.current.sections.map(rescale) };
    setSections(list => list.map(rescale));
  }, [scale]);

  const pieceLabels = useMemo(() => parsePieceLabels(cutList.text), [cutList.text]);
  const partPieces = (id: string) => pieces.filter(piece => piece.part === id);
  const pieceLabel = (piece: { key: string; part: string }) => pieceLabels.get(piece.key) ??
    `${visibleParts?.find(part => part.id === piece.part)?.label ?? 'Piece'} · ${String(partPieces(piece.part).indexOf(piece) + 1)}`;
  // A legend part ID or piece key as a target; a piece of a single-piece part is the part itself.
  const resolve = (key: string | null) => {
    if (!key) return null;
    const direct = visibleParts?.find(part => part.id === key);
    const piece = direct ? undefined : pieces.find(candidate => candidate.key === key);
    const part = direct ?? visibleParts?.find(candidate => candidate.id === piece?.part);
    if (!part) return null;
    return piece && partPieces(part.id).length > 1 ? { key: piece.key, part, piece, label: pieceLabel(piece) } : { key: part.id, part, piece: undefined, label: part.label };
  };
  type Target = NonNullable<ReturnType<typeof resolve>>;
  // Edges and vertices are measured, not hidden: they belong to a part for labels only. A
  // face stands for its part when hiding, fading or isolating, as in Onshape.
  const resolveEntity = (key: string | null) => {
    const entity = key ? viewer?.entity(key) : undefined;
    if (!key || !entity) return null;
    const owner = resolve(entity.piece ?? entity.part);
    const kind = entity.kind === 'face' ? 'Face' : entity.kind === 'edge' ? 'Edge' : 'Vertex';
    return { key, entity, owner, label: owner ? `${kind} · ${owner.label}` : kind };
  };
  type EntityTarget = NonNullable<ReturnType<typeof resolveEntity>>;
  const items = selected.map(key => resolve(key) ?? resolveEntity(key)).filter((item): item is Target | EntityTarget => !!item);
  // The selected parts and pieces, which the legend shows; appearance actions apply to them
  // and to the parts of selected faces.
  const selection = items.filter((item): item is Target => 'part' in item);
  const acting = [...selection, ...items.flatMap(item => 'entity' in item && item.entity.kind === 'face' && item.owner ? [item.owner] : [])]
    .filter((target, i, all) => all.findIndex(other => other.key === target.key) === i);
  // Selected faces, edges and vertices are measured automatically, as in Onshape, once per
  // selection, as faces can be large.
  const measured = items.flatMap((item): Measurable[] => {
    if (!('entity' in item)) return [];
    const { entity } = item;
    if (entity.kind === 'face') return [{ kind: 'face', triangles: entity.triangles, area: entity.area, center: entity.center, normal: entity.normal }];
    if (entity.kind === 'edge') return [{ kind: 'edge', points: entity.points, closed: entity.closed, length: entity.length }];
    return [{ kind: 'vertex', position: entity.position }];
  });
  // The keys name the same entities until the model changes; a new scene (as for new units)
  // reuses them, so it measures afresh too.
  const measuredKey = items.filter(item => 'entity' in item).map(item => item.key).join(' ');
  // eslint-disable-next-line react-hooks/exhaustive-deps
  const measurement = useMemo(() => measure(measured), [measuredKey, viewer]);
  // Lengths in the model's units first, then the other; inches snap to 64ths within float precision.
  const inchText = (mm: number) => {
    const value = mm / 25.4, sixtyFourths = Math.round(value * 64);
    return Math.abs(value - sixtyFourths / 64) < 2e-5 ? `${inches(sixtyFourths / 64)}″` : `${value.toFixed(3)}″`;
  };
  const formatLength = (mm: number) => {
    const mmText = `${mm.toFixed(2)} mm`;
    return units === 'inches' ? [inchText(mm), mmText] : [mmText, inchText(mm)];
  };
  // A section's depth, which may be negative, in the model's units.
  const depthText = (mm: number) => {
    const text = units === 'inches' ? inchText(Math.abs(mm)) : `${Math.abs(mm).toFixed(1)} mm`;
    return mm < 0 && /[1-9]/.test(text) ? `−${text}` : text;
  };
  // Areas in the model's units first too, square inches to three places.
  const formatArea = (mm2: number) => {
    const square = [`${mm2.toFixed(2)} mm²`, `${(mm2 / 25.4 ** 2).toFixed(3)} in²`];
    return units === 'inches' ? [square[1], square[0]] : square;
  };
  const formatRow = (row: MeasureRow) => row.unit === 'angle' ? [`${row.value.toFixed(2)}°`, ''] : row.unit === 'area' ? formatArea(row.value) : formatLength(row.value);
  const measurementKey = measurement ? JSON.stringify(measurement) : '';
  useEffect(() => {
    if (!viewer) return;
    const shown = measurementKey ? JSON.parse(measurementKey) as NonNullable<typeof measurement> : null;
    viewer.setMeasurement(shown ? { line: shown.line, anchor: shown.anchor, text: formatRow(shown.rows[0])[0] } : null);
    // formatRow depends only on the units, and a change of units rebuilds the viewer.
    // oxlint-disable-next-line react-hooks/exhaustive-deps
  }, [viewer, measurementKey]);
  const selectionKey = items.map(item => item.key).join(' ');
  useEffect(() => {
    viewer?.setAppearance(appearances, selectionKey ? selectionKey.split(' ') : []);
  }, [viewer, appearances, selectionKey]);
  // Clicking a part or piece adds it to the selection or removes it; empty space clears it.
  // A whole group absorbs its selected pieces, and clicking one piece of a selected group
  // leaves the group's other pieces selected.
  const toggleSelect = (key: string | null) => {
    if (resolveEntity(key)) {
      setSelected(previous => previous.includes(key ?? '') ? previous.filter(item => item !== key) : [...previous, key ?? '']);
      return;
    }
    const target = resolve(key);
    if (!target) { setSelected([]); return; }
    const siblings = partPieces(target.part.id).map(piece => piece.key);
    setSelected(previous => {
      const current = previous.map(item => resolve(item)?.key ?? (resolveEntity(item) ? item : undefined)).filter((item): item is string => !!item);
      if (current.includes(target.key)) return current.filter(item => item !== target.key);
      if (target.piece && current.includes(target.part.id)) return [...current.filter(item => item !== target.part.id), ...siblings.filter(item => item !== target.key)];
      if (!target.piece) return [...current.filter(item => !siblings.includes(item)), target.key];
      return [...current, target.key];
    });
  };
  // Where each face was clicked, so a section can be set through it.
  const faceClicks = useRef(new Map<string, PickedFace>());
  // A click selects, or while picking, sets the plane through the face clicked, or with the
  // section off, turns it on through that face.
  const pick = useRef<(key: string | null, face: PickedFace | null) => void>(toggleSelect);
  pick.current = (key, face) => {
    if (picking === null) {
      if (key?.startsWith('face:') && face) faceClicks.current.set(key, face);
      toggleSelect(key);
      return;
    }
    if (!face || !viewer) return;
    const plane = startSection(facePlane(face.point, face.normal), tuple(viewer.sourceMin), tuple(viewer.size));
    if (picking < sections.length) setPlane(picking, plane);
    else { setSections([...sections, plane]); setActive(sections.length); }
    setPicking(null);
  };
  // Hovering an edge or vertex marks the part it belongs to in the legend.
  const hoverTarget = resolve(canvasHover) ?? resolveEntity(canvasHover)?.owner ?? null;
  // Pointing at or focusing a legend entry, piece or selected item lights it in 3D.
  const hoverProps = (key: string) => ({
    onMouseEnter: () => { viewer?.setHover(key); }, onMouseLeave: () => { viewer?.setHover(null); },
    onFocus: () => { viewer?.setHover(key); }, onBlur: () => { viewer?.setHover(null); },
  });
  // A piece's own setting overrides its legend part's.
  const look = (key: string) => {
    const piece = pieces.find(candidate => candidate.key === key);
    const value = appearances[key] ?? (piece ? appearances[piece.part] : undefined);
    return { hidden: !!value?.hidden, opacity: value?.opacity ?? 1 };
  };
  const changed = (key: string) => look(key).hidden || look(key).opacity < 1;
  const lookLabel = (key: string) => look(key).hidden ? ' · hidden' : look(key).opacity < 1 ? ` · ${String(Math.round(look(key).opacity * 100))}%` : '';
  const setLook = (key: string, change: { hidden?: boolean; opacity?: number }) => {
    const isPiece = pieces.some(piece => piece.key === key);
    const current = look(key);
    setAppearances(previous => {
      if (isPiece) return { ...previous, [key]: { ...current, ...change } };
      // A part-wide change replaces its pieces' own settings.
      const keep = Object.entries(previous).filter(([id]) => !partPieces(key).some(piece => piece.key === id));
      return { ...Object.fromEntries(keep), [key]: { ...previous[key], ...change } };
    });
  };
  const setLooks = (targets: Target[], change: (key: string) => { hidden?: boolean; opacity?: number }) => {
    for (const target of targets) setLook(target.key, change(target.key));
  };
  // Isolate (hide everything else) and ghost (fade it) are toggles: repeating the same one
  // restores the appearance from before, unless something has changed since it was applied.
  const [isolation, setIsolation] = useState<{ mode: 'hide' | 'ghost'; previous: PartAppearances; applied: PartAppearances } | null>(null);
  const isolated = (mode: 'hide' | 'ghost') => isolation?.mode === mode && isolation.applied === appearances;
  const toggleIsolation = (mode: 'hide' | 'ghost', targets: Target[]) => {
    if (isolation && isolated(mode)) {
      setAppearances(isolation.previous);
      setIsolation(null);
    } else if (targets.length && visibleParts) isolate(targets, mode, visibleParts);
  };
  const isolate = (targets: Target[], mode: 'hide' | 'ghost', parts: NonNullable<typeof visibleParts>) => {
    const others = mode === 'hide' ? { hidden: true } : { opacity: 0.15 };
    const kept = new Set(targets.map(target => target.part.id));
    const next: PartAppearances = Object.fromEntries(parts.filter(part => !kept.has(part.id)).map(part => [part.id, others]));
    // Within a partly selected group, only its selected pieces stay.
    for (const id of kept) if (!targets.some(target => target.key === id)) {
      for (const piece of partPieces(id)) if (!targets.some(target => target.key === piece.key)) next[piece.key] = others;
    }
    setAppearances(next);
    setIsolation({ mode, previous: isolated('hide') || isolated('ghost') ? isolation?.previous ?? {} : appearances, applied: next });
  };
  const changedParts = visibleParts?.filter(part => changed(part.id) || partPieces(part.id).some(piece => changed(piece.key))).length ?? 0;
  const allHidden = (targets: Target[]) => targets.length > 0 && targets.every(target => look(target.key).hidden);
  const hideOrShow = (targets: Target[]) => {
    const show = allHidden(targets);
    setLooks(targets, key => ({ hidden: !show, opacity: look(key).opacity || 1 }));
  };
  // Shows the hidden targets, otherwise every hidden part and piece; fades are kept.
  const toggleTransparent = (targets: Target[]) => {
    const fade = targets.every(target => look(target.key).opacity >= 1);
    setLooks(targets, () => ({ hidden: false, opacity: fade ? 0.3 : 1 }));
  };
  // A default plane opens through the middle of the model. Shift+X brings back every plane of
  // the last section, in order, with the same one active; with none yet, it cuts through the
  // selected face, or else the front plane.
  const start = (plane: DefaultPlane) => viewer && startSection(defaultPlanes[plane], tuple(viewer.sourceMin), tuple(viewer.size));
  // The selected face, the last one clicked, if any: a plane's Face, Add plane and, with no
  // section to bring back, Shift+X cut through it, where it was clicked.
  const selectedFace = [...selected].reverse().map(key => faceClicks.current.get(key)).find(face => !!face);
  const throughFace = () => selectedFace && viewer && startSection(facePlane(selectedFace.point, selectedFace.normal), tuple(viewer.sourceMin), tuple(viewer.size));
  // A plane's menu: a default plane, or Face, through the selected face or else the next one clicked.
  const choosePlane = (index: number, value: string) => {
    const next = value === 'face' ? throughFace() : start(value as DefaultPlane);
    setPicking(next ? null : index);
    if (next) setPlane(index, next);
  };
  // Alt+Shift+X: the active plane through the selected face, as its menu's Selected face does,
  // or with none selected, through the next face clicked.
  const toFace = () => {
    const face = throughFace();
    setPicking(face ? null : sections.length ? active : 0);
    if (face && sections.length) setPlane(active, face);
    else if (face) { setSections([face]); setActive(0); }
  };
  const toggleSection = () => {
    setPicking(null);
    if (sections.length) { setSections([]); setActive(0); return; }
    const restored = lastSections.current ?? { sections: [throughFace() ?? start('front')].filter(item => !!item), active: 0 };
    setSections(restored.sections);
    setActive(restored.active);
  };
  // Another plane, as Onshape allows up to three: the first default plane not yet used, so a
  // second plane leaves a quarter of the model and a third an eighth. It becomes the active one.
  const addSection = () => {
    const used = new Set(sections.map(item => item.reference.plane));
    // The selected face, unless a plane already passes where it was clicked.
    const face = throughFace();
    const faceUsed = !!face && sections.some(item => item.reference.anchor?.every((n, i) => n === face.reference.anchor?.[i]));
    const next = face && !faceUsed ? face : start((['front', 'right', 'top'] as const).find(plane => !used.has(plane)) ?? 'front');
    if (!next || sections.length >= maxSections) return;
    setSections([...sections, next]);
    setActive(sections.length);
  };
  const removeSection = (index: number) => {
    setSections(sections.filter((_, other) => other !== index));
    setActive(Math.max(0, Math.min(active > index ? active - 1 : active, sections.length - 2)));
    setPicking(null);
  };
  // Selected parts and pieces join those left whole.
  const excludeSelection = () => { setExcluded(current => [...new Set([...current, ...acting.map(target => target.key)])]); };
  // Look back along a plane's normal, at its cut face on.
  const viewNormal = (index: number) => {
    if (index < sections.length) viewer?.lookAlong(sectionPlane(sections[index]).normal);
  };
  // Dragging a plane's manipulator makes it active and moves or tilts it from where the drag
  // began, tilts to a tenth of a degree; clicking its arrow flips it.
  const dragStart = useRef<SectionState | null>(null);
  const onHandle = useRef<(drag: HandleDrag) => void>(() => undefined);
  onHandle.current = (drag) => {
    setActive(drag.plane);
    if (drag.kind === 'flip') { setPlane(drag.plane, current => ({ ...current, flipped: !current.flipped })); return; }
    const start = dragStart.current ?? (drag.plane < sections.length ? sections[drag.plane] : null);
    if (!start) return;
    dragStart.current = drag.done ? null : start;
    if (drag.kind === 'depth') {
      const arrow = sectionPlane(start).normal;
      setPlane(drag.plane, { ...start, point: [0, 1, 2].map(i => start.point[i] + arrow[i] * drag.distance) as Vec3 });
      return;
    }
    const tilt: [number, number] = [...start.tilt];
    tilt[drag.axis] = Math.round((start.tilt[drag.axis] + drag.degrees) * 10) / 10;
    setPlane(drag.plane, { ...start, tilt });
  };
  // Onshape-style keys: Y hides, Shift+I ghosts everything else, Shift+T toggles transparency,
  // and Space (from the 3D view) clears the selection. Shift+Y shows every part and clears
  // fades, transparency and isolation, as Show all parts does, where Onshape's shows hidden
  // parts only. Shift+X turns the section off and on, Alt+X adds a plane as Add plane does (or
  // with the section off, turns it on), Alt+Shift+X moves the active plane to the selected face,
  // 1–3 make that plane active, Delete or Backspace removes the active plane while another is
  // left, N views normal to the active plane, and Escape stops picking a face. Actions apply to the selection or, with nothing selected, to the part under
  // the cursor. Returns whether the key was used. From the 3D view Space is always used, so it
  // never scrolls the page. Models without a legend have no parts, but their edges and corners
  // can be selected, so Space works for every model.
  const runShortcut = (event: { key: string; code: string; shiftKey: boolean; altKey: boolean }, fromCanvas: boolean) => {
    const { code, shiftKey: shift, altKey: alt } = event;
    const hovered = () => resolve(viewer?.hovered() ?? null);
    // A selected edge or vertex stands for the part it belongs to.
    const owners = items.map(item => 'part' in item ? item : item.owner).filter((target): target is Target => !!target)
      .filter((target, i, all) => all.findIndex(other => other.key === target.key) === i);
    const targets = ['KeyY', 'KeyI', 'KeyT'].includes(code) && !alt
      ? owners.length ? owners : [hovered()].filter((target): target is Target => !!target) : [];
    if (code === 'KeyX' && shift && !alt) toggleSection();
    else if (code === 'KeyX' && alt && shift) toFace();
    else if (code === 'KeyX' && alt && !shift) {
      setPicking(null);
      if (sections.length) addSection();
      else toggleSection();
    } else if (/^Digit[1-3]$/.test(code) && !shift && !alt && Number(code.slice(5)) <= sections.length) {
      setActive(Number(code.slice(5)) - 1);
      setPicking(null);
    } else if ((code === 'Delete' || code === 'Backspace') && !shift && !alt && sections.length > 1) removeSection(active);
    else if (code === 'KeyN' && !shift && !alt && sections.length) viewNormal(active);
    else if (code === 'Escape' && picking !== null) setPicking(null);
    else if (code === 'Space' && fromCanvas) setSelected(current => current.length ? [] : current);
    else if (code === 'KeyY' && !shift && targets.length && !allHidden(targets)) setLooks(targets, key => ({ hidden: true, opacity: look(key).opacity || 1 }));
    else if (code === 'KeyY' && shift && !alt && changedParts > 0) setAppearances({});
    else if (code === 'KeyI' && shift && (targets.length || isolated('ghost'))) toggleIsolation('ghost', targets);
    else if (code === 'KeyT' && shift && targets.length) toggleTransparent(targets);
    else return false;
    return true;
  };
  // Onshape's named views, Shift+1 to Shift+7, work for every model, with or without a legend.
  const namedView = (event: { code: string; shiftKey: boolean; altKey: boolean }) => event.shiftKey && !event.altKey ? viewKeys[event.code] : undefined;
  // From the 3D view or the part legend, never while typing in a field.
  const onShortcut = (event: KeyboardEvent<HTMLDivElement>) => {
    const target = event.target as HTMLElement;
    if (event.ctrlKey || event.metaKey || !(target.tagName === 'CANVAS' || target.closest('#cad-legend')) ||
        target.matches('input:not([type=range]), select, textarea')) return;
    const view = namedView(event);
    if (view) viewer?.view(view);
    else if (!runShortcut(event, target.tagName === 'CANVAS')) return;
    event.preventDefault();
    event.stopPropagation();
  };
  // With nothing focused, shortcuts still work while the pointer is over the model.
  const latestShortcut = useRef(runShortcut);
  latestShortcut.current = runShortcut;
  useEffect(() => {
    if (!viewer) return;
    const onKey = (event: globalThis.KeyboardEvent) => {
      const active = document.activeElement;
      if (event.defaultPrevented || event.ctrlKey || event.metaKey ||
          (active && active !== document.body) || !viewer.pointerInside()) return;
      const view = namedView(event);
      if (view) { viewer.view(view); event.preventDefault(); }
      else if (latestShortcut.current(event, true)) event.preventDefault();
    };
    document.addEventListener('keydown', onKey);
    return () => { document.removeEventListener('keydown', onKey); };
  }, [viewer]);

  // Mouse use of the viewer's own controls (toolbar, display controls, legend and the panel
  // headings) hands focus back to the 3D view, so keys keep their viewer meaning: Space clears
  // the selection instead of pressing the clicked button again. Keyboard use and the parameter
  // form keep their focus.
  const pointerTarget = useRef<EventTarget | null>(null);
  const focusView = () => { if (!status) viewer?.focus(); };
  const viewerControl = (target: EventTarget | null, controls: string) => {
    const control = target instanceof Element ? target.closest(controls) : null;
    return !!control?.closest('.cad-workspace-toolbar, .cad-viewer, #cad-legend, .cad-panel > summary');
  };
  // Immediately for a control, before fullscreen records the focus to restore on exit. A label
  // focuses its checkbox or slider only after the click, so other clicks check focus then.
  const onWorkspaceClick = (event: MouseEvent<HTMLDivElement>) => {
    const controls = 'button, summary, input[type=checkbox], input[type=range]';
    if (event.detail === 0) return;
    if (viewerControl(event.target, controls)) focusView();
    else setTimeout(() => { if (viewerControl(document.activeElement, controls)) focusView(); });
  };
  // A dropdown hands focus back only when the pointer opened it, so arrow keys can still change it.
  const onWorkspaceChange = (event: ChangeEvent<HTMLDivElement>) => {
    if (event.target === pointerTarget.current && viewerControl(event.target, 'select')) focusView();
  };

  const reset = () => {
    setMode('edges');
    setSections([]);
    setActive(0);
    setExcluded([]);
    setPicking(null);
    viewer?.reset();
  };
  const onCompiled = useCallback((model: CompiledModel) => {
    if (!viewer) throw new Error('The 3D view is unavailable.');
    const { geometry, parts, from } = modelGeometry(model.display, model.stl, entry.customizer?.parts, genericParts);
    if (scale !== 1) geometry.scale(scale, scale, scale);
    latestModel.current = model;
    try { viewer.replaceGeometry(geometry); }
    catch (error) { geometry.dispose(); throw error; }
    setVisibleParts(parts);
    setPartsFrom(from);
    setPieces(geometryPieces(geometry));
    setRevision((revision) => revision + 1);
  }, [viewer, entry.customizer?.parts, genericParts, scale]);

  return (
    <section className="cad" aria-label="CAD model">
      <p className="cad-description">{entry.description}</p>
      {entry.customizer?.drawings && <p className="cad-drawing-jump"><a href="#cad-drawings-title">View drawings ↓</a></p>}
      <div ref={workspace} className="cad-workspace" data-fullscreen={fullscreen || undefined} data-controls-hidden={(fullscreen && controlsHidden) || undefined}
        onKeyDown={(event) => { pointerTarget.current = null; onShortcut(event); }} onPointerDown={(event) => { pointerTarget.current = event.target; }}
        onClick={onWorkspaceClick} onChange={onWorkspaceChange}
        role={fullscreen ? 'dialog' : undefined} aria-modal={fullscreen || undefined} aria-label={fullscreen ? `${entry.title} fullscreen viewer` : undefined}>
        <div className="cad-workspace-toolbar">
          <span className="cad-workspace-title">{entry.title}</span>
          {fullscreen && <button type="button" onClick={() => { setControlsHidden(!controlsHidden); }}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.75" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" focusable="false">
              <path d={controlsHidden ? 'M4 4h16v16H4zM4 14h16M9 9l3-3 3 3' : 'M4 4h16v16H4zM4 14h16M9 6l3 3 3-3'} />
            </svg>
            {controlsHidden ? 'Show controls' : 'Hide controls'}
          </button>}
          <button ref={toggleButton} type="button" aria-pressed={fullscreen} onClick={() => { if (fullscreen) void leave(); else void enter(); }}>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.75" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" focusable="false">
              <path d={fullscreen ? 'M4 9h5V4m6 0v5h5M4 15h5v5m6 0v-5h5' : 'M9 4H4v5m11-5h5v5M4 15v5h5m11-5v5h-5'} />
            </svg>
            {fullscreen ? 'Exit fullscreen' : 'Fullscreen'}
          </button>
        </div>
        <div className="cad-workbench" data-has-panels={hasPanels || undefined}>
        <div className="cad-viewer">
          <div className="cad-stage" data-picking={picking !== null || undefined}>
            <div ref={host} className="cad-canvas" aria-hidden={!!status} />
            {status && <div className="cad-fallback">
              <img className={entry.previewDark ? 'cad-preview-light' : ''} src={`${entry.href}${entry.preview}`} alt={entry.title} />
              {entry.previewDark && <img className="cad-preview-dark" src={`${entry.href}${entry.previewDark}`} alt={entry.title} />}
              <p role="status">{status}</p>
            </div>}
            {!status && measured.length > 0 && <div className="cad-measure" role="status" aria-live="polite">
              <strong>Measure</strong>
              {measurement ? <dl>{measurement.rows.map(row => {
                const [primary, secondary] = formatRow(row);
                return <div key={row.label}><dt>{row.label}</dt><dd>{primary}{secondary && <span>{secondary}</span>}</dd></div>;
              })}</dl> : <p>{measured.length === 1 ? 'Select another edge or vertex to measure a distance.' : 'Select up to two items, or only edges, to measure.'}</p>}
            </div>}
            {!status && <span className="cad-stage-label" aria-hidden="true">{picking !== null ? `Click a face to set ${sections.length > 1 ? `plane ${String(picking + 1)}` : 'the section'} through it`
              : sections.length === 1 ? `${planeNames[sections[0].reference.plane]} section · depth ${depthText(sectionDepth(sections[0]))}${sections[0].tilt.some(Boolean) ? ` · tilted ${sections[0].tilt.map(angle => `${String(angle)}°`).join(', ')}` : ''}`
                : sections.length ? `${String(sections.length)} section planes, ${String(active + 1)} active · ${sections.map(item => `${planeNames[item.reference.plane]} ${depthText(sectionDepth(item))}${item.tilt.some(Boolean) ? ' tilted' : ''}`).join(' · ')}`
                  : `Z up · ${units === 'inches' ? 'inches' : 'mm'}`}</span>}
          </div>
          <p id="cad-help" className="cad-help">Right-drag to rotate, Ctrl+right-drag or middle-drag to pan, and scroll or pinch to zoom, each about the point under the cursor · on touch, one finger rotates and two fingers pan and zoom. Click a face, edge or corner of the cube at the top right to look from that side; its arrows turn the view 90° about the screen’s axes, its curved arrows roll it, and its Views menu or Shift+1–7 give the front, back, left, right, top, bottom and isometric views. The view is orthographic, as in Onshape; tick Perspective for a perspective one. Focus the model and use arrow keys to rotate, +/− to zoom. Tick Section to cut the model, and set each plane to a default plane or a face from its menu; with a face selected, the menu’s Selected face and Add plane cut through that face. Each plane has its own arrow: drag it to move the plane and its arcs to tilt it, or click the arrow to flip it. Add plane (Alt+X) cuts by up to three planes, removing what lies beyond any of them, each with its own row of controls; 1–3 make a plane active, Delete removes the active one, and Alt+Shift+X moves it to the selected face, or with none selected, the next face clicked. Leave selection uncut keeps selected parts whole. N views normal to the active plane, and Shift+X turns the section off and back on with all its planes (the first time, through a selected face).{hasLegend
            ? ' Click faces, edges or corners, or parts in the legend, to add them to the selection or remove them; click empty space to clear it. A selected face stands for its part: Y hides; Shift+Y shows every part and clears fades, as Show all parts does; Shift+I fades everything else and restores it when pressed again; Shift+T toggles transparency; Space clears the selection. With nothing selected, keys act on the part under the cursor.'
            : ' Click faces, edges or corners to add them to the selection or remove them, measuring edges and corners; click empty space to clear it. Space clears the selection.'}</p>
          <fieldset className="cad-controls" disabled={!viewer || !!status}>
            <legend className="sr-only">Model display controls</legend>
            <label>Display
              <select value={mode} onChange={(event) => { setMode(event.target.value as RenderMode); }}>
                <option value="edges">Solid + edges</option>
                <option value="solid">Solid</option>
                <option value="wireframe">Wireframe</option>
              </select>
            </label>
            <label className="cad-checkbox"><input type="checkbox" checked={perspective} onChange={(event) => { setPerspective(event.target.checked); savePerspective(event.target.checked); }} />Perspective</label>
            <label className="cad-checkbox"><input type="checkbox" checked={sections.length > 0} aria-keyshortcuts="Shift+X" onChange={toggleSection} />Section</label>
            <button type="button" onClick={reset}>Reset view</button>
            {picking !== null && <p className="cad-section-pick" role="status">Click a face of the model to set {sections.length > 1 ? `plane ${String(picking + 1)}` : 'the section'} through it.{' '}
              <button type="button" onClick={() => { setPicking(null); }} aria-keyshortcuts="Escape">Cancel</button></p>}
            {viewer && sections.length > 0 && <div className="cad-section-planes" role="group" aria-label="Section planes" data-several={sections.length > 1 || undefined}>
              {sections.map((item, index) => {
                const [low, high] = depthRange(item.reference, tuple(viewer.sourceMin), tuple(viewer.size));
                const depth = sectionDepth(item), inch = units === 'inches', axes = planeAxes(item.reference), n = String(index + 1);
                // Pointing at a row or tabbing into it makes its plane active.
                const activate = () => { if (index !== active) setActive(index); };
                const current = index === active && sections.length > 1;
                return <div key={index} className="cad-section-plane" role="group" aria-label={`Plane ${n}`} aria-current={current || undefined}
                  title={sections.length > 1 && !current ? `Make plane ${n} active (${n})` : undefined} onPointerDown={activate} onFocus={activate}>
                  <span className="cad-section-reference">
                    <label>Plane {n}
                      <select value={picking === index ? 'face' : item.reference.plane} onChange={(event) => { choosePlane(index, event.target.value); }}>
                        <option value="front">Front plane</option>
                        <option value="top">Top plane</option>
                        <option value="right">Right plane</option>
                        <option value="face">{item.reference.plane === 'face' ? 'Face' : selectedFace ? 'Selected face' : 'Face…'}</option>
                      </select>
                    </label>
                    {sections.length > 1 && <button type="button" className="cad-section-remove" aria-label={`Remove plane ${n}`}
                      title={current ? 'Remove the active plane (Delete)' : `Remove plane ${n}`} aria-keyshortcuts={current ? 'Delete Backspace' : undefined}
                      onClick={() => { removeSection(index); }}>×</button>}
                  </span>
                  <label className="cad-slider">Depth <output>{depthText(depth)}</output>
                    <input type="range" min={low} max={high} step={(high - low) / 1000 || 0.001} value={Math.min(high, Math.max(low, depth))}
                      aria-valuetext={`${depthText(depth)} from the ${planeNames[item.reference.plane].toLowerCase()}`}
                      onChange={(event) => { setPlane(index, withDepth(item, Number(event.target.value))); }} />
                  </label>
                  <DraftNumber label="Exact depth" step={inch ? 1 / 64 : 0.1} unit={inch ? 'in' : 'mm'}
                    value={inch ? Number((depth / 25.4).toFixed(4)) : Number(depth.toFixed(2))}
                    onValue={(value) => { setPlane(index, withDepth(item, inch ? value * 25.4 : value)); }} />
                  {axes.map((axis, which) => <DraftNumber key={which} label={`Tilt about ${axisName(axis) ?? (which ? 'the second axis' : 'the first axis')}`} step={1} unit="°"
                    value={item.tilt[which]} onValue={(value) => {
                      const tilt: [number, number] = [...item.tilt];
                      tilt[which] = value;
                      setPlane(index, { ...item, tilt });
                    }} />)}
                  <button type="button" disabled={!item.tilt.some(Boolean)} onClick={() => { setPlane(index, { ...item, tilt: [0, 0] }); }}>Square up</button>
                  <label className="cad-checkbox"><input type="checkbox" checked={item.flipped} onChange={(event) => { setPlane(index, { ...item, flipped: event.target.checked }); }} />Flip cut</label>
                  <button type="button" onClick={() => { viewNormal(index); }} aria-keyshortcuts={index === active ? 'N' : undefined}
                    title={index === active ? 'View normal to the plane (N)' : 'View normal to the plane'}>View normal</button>
                  <button type="button" onClick={() => { setPicking(index); }} aria-keyshortcuts={index === active ? 'Alt+Shift+X' : undefined}
                    title={index === active ? 'Set the plane through a face you click (Alt+Shift+X, or with a face selected, through it)' : undefined}>Pick a face</button>
                </div>;
              })}
              {(sections.length < maxSections || hasLegend) && <div className="cad-section-actions">
                {sections.length < maxSections && <button type="button" title="Add plane (Alt+X)" aria-keyshortcuts="Alt+X" onClick={addSection}>Add plane</button>}
                {hasLegend && <button type="button" disabled={!acting.length} onClick={excludeSelection}>Leave selection uncut</button>}
                {hasLegend && excluded.length > 0 && <span className="cad-section-excluded">
                  <span>Uncut:</span>
                  {excluded.map(key => <button key={key} type="button" className="cad-section-uncut" title="Cut it again" onClick={() => { setExcluded(current => current.filter(item => item !== key)); }}>
                    {resolve(key)?.label ?? 'Part not shown'} <span aria-hidden="true">×</span></button>)}
                </span>}
              </div>}
            </div>}
          </fieldset>
          {viewer && <p className="cad-dimensions">Bounds: {units === 'inches'
            ? `${[viewer.size.x, viewer.size.y, viewer.size.z].map(inchText).join(' × ')} (X × Y × Z) · ${viewer.size.x.toFixed(1)} × ${viewer.size.y.toFixed(1)} × ${viewer.size.z.toFixed(1)} mm`
            : `${viewer.size.x.toFixed(1)} × ${viewer.size.y.toFixed(1)} × ${viewer.size.z.toFixed(1)} mm (X × Y × Z)`}</p>}
          {downloads && !entry.customizer && <div className="cad-downloads">
            <a href={modelUrl} download>Download STL ↓</a>
            {entry.source && <a href={`${entry.href}${entry.source}`} download>OpenSCAD source ↓</a>}
            {entry.sourceUrl && <a href={entry.sourceUrl}>CAD source ↗</a>}
            <PrintProjectLinks entry={entry} />
          </div>}
        </div>
        <div className="cad-sidebar" hidden={!hasPanels}>
          {hasLegend && <details id="cad-legend" className="cad-panel" open={legendOpen} onToggle={(event) => { setLegendOpen(event.currentTarget.open); }}>
            <summary>Part legend</summary>
            <p className="cad-part-hint">{partsFrom && `${partsHints[partsFrom]} `}
              Click a part in the model or below to fade, hide or isolate it.</p>
            <ul className="cad-part-key" aria-label="Part colors">
              {visibleParts.map((part) => <li key={part.id}>
                <button type="button" className="cad-part-select" aria-pressed={selection.some(target => target.key === part.id)}
                  data-hidden={look(part.id).hidden || undefined} data-piece-selected={selection.some(target => target.piece && target.part.id === part.id) || undefined}
                  data-hovered={hoverTarget?.part.id === part.id || undefined} {...hoverProps(part.id)}
                  onClick={() => { toggleSelect(part.id); }}>
                  <i className="cad-part-swatch" aria-hidden="true" style={{ '--part-color': part.color, '--part-dark-color': part.darkColor } as CSSProperties} />
                  <span>{part.label}{changed(part.id) ? lookLabel(part.id) : partPieces(part.id).some(piece => changed(piece.key)) ? ' · pieces changed' : ''}</span>
                </button>
              </li>)}
            </ul>
            {items.length > 0 && <div className="cad-part-controls" role="group" aria-label="Selection">
              <p>Selected: {items.length === 1
                ? <><strong>{items[0].label}</strong>{'part' in items[0] && items[0].piece && <> · in {items[0].part.label}</>}</>
                : <strong>{items.length} items</strong>}</p>
              {items.length > 1 && <ul className="cad-piece-list" aria-label="Selected items">
                {items.map(target => <li key={target.key}>
                  <button type="button" className="cad-part-select" title="Remove from the selection" data-hovered={canvasHover === target.key || hoverTarget?.key === target.key || undefined}
                    {...hoverProps(target.key)} onClick={() => { toggleSelect(target.key); }}>
                    <span>{target.label}{'part' in target ? lookLabel(target.key) : ''}</span><span aria-hidden="true">×</span>
                  </button>
                </li>)}
              </ul>}
              {acting.length > 0 && <>
              <label className="cad-slider">Opacity <output>{Math.round(look(acting[0].key).opacity * 100)}%</output>
                <input type="range" min="0" max="100" step="5" value={Math.round(look(acting[0].key).opacity * 100)}
                  onChange={(event) => { const opacity = Number(event.target.value) / 100; setLooks(acting, () => ({ opacity, hidden: false })); }} />
              </label>
              <div className="cad-part-actions">
                <button type="button" onClick={() => { hideOrShow(acting); }} title={allHidden(acting) ? 'Show' : 'Hide (Y)'}
                  aria-keyshortcuts={allHidden(acting) ? undefined : 'Y'}>
                  {allHidden(acting) ? 'Show' : 'Hide'}
                </button>
                <button type="button" onClick={() => { toggleIsolation('hide', acting); }} aria-pressed={isolated('hide')}
                  title={isolated('hide') ? 'Restore the other parts' : 'Hide everything else'}>{isolated('hide') ? 'Unisolate' : 'Isolate'}</button>
                <button type="button" onClick={() => { toggleIsolation('ghost', acting); }} aria-pressed={isolated('ghost')}
                  title={isolated('ghost') ? 'Restore the other parts (Shift+I)' : 'Fade everything else (Shift+I)'} aria-keyshortcuts="Shift+I">{isolated('ghost') ? 'Unghost others' : 'Ghost others'}</button>
              </div>
              </>}
              <div className="cad-part-actions">
                <button type="button" onClick={() => { setSelected([]); }} title="Clear the selection (Space)" aria-keyshortcuts="Space">Clear selection</button>
              </div>
              {selection.length === 1 && items.length === 1 && (selection[0].piece
                ? <button type="button" className="cad-piece-up" onClick={() => { setSelected([selection[0].part.id]); }}>Select all {selection[0].part.label}</button>
                : partPieces(selection[0].part.id).length > 1 && <ul className="cad-piece-list" aria-label={`Pieces of ${selection[0].part.label}`}>
                  {partPieces(selection[0].part.id).map(piece => <li key={piece.key}>
                    <button type="button" className="cad-part-select" data-hidden={look(piece.key).hidden || undefined}
                      data-hovered={hoverTarget?.key === piece.key || undefined} {...hoverProps(piece.key)} onClick={() => { setSelected([piece.key]); }}>
                      <span>{pieceLabel(piece)}{lookLabel(piece.key)}</span>
                    </button>
                  </li>)}
                </ul>)}
            </div>}
            {changedParts > 0 && <button type="button" className="cad-part-reset" onClick={() => { setAppearances({}); }} title="Show all parts and clear fades (Shift+Y)" aria-keyshortcuts="Shift+Y">Show all parts ({changedParts} changed)</button>}
          </details>}
          {entry.customizer && entry.source && <details id="cad-parameter-panel" className="cad-panel" open={parametersOpen} onToggle={(event) => { setParametersOpen(event.currentTarget.open); }}>
            <summary>Model parameters</summary>
            <ParametricControls entry={{ ...entry, source: entry.source }} local={local} available={!!viewer && !status} onCompiled={onCompiled} onOutput={setCutList} onDrawings={setDrawings} onViewCutList={fullscreen ? viewCutList : undefined}
              worksheets={worksheets} onWorksheets={setWorksheets} />
          </details>}
        </div>
        </div>
      </div>
      {entry.customizer?.drawings && <DrawingSheets output={drawings} title={entry.title} cutList={!!entry.customizer.cutList} />}
      {entry.customizer?.sheetLayout && <SheetLayoutTable output={cutList} title={entry.title} filename={entry.model.replace(/\.stl$/, '-sheet-layout.csv')} palette={entry.customizer.parts}
        draft={worksheets.sheetLayout} onDraft={onSheetLayout} />}
      {entry.customizer?.cutList && <CutListTable output={cutList} title={entry.title} filename={entry.model.replace(/\.stl$/, '-cut-list.csv')} palette={entry.customizer.parts}
        draft={worksheets.cutList} onDraft={onCutList} />}
      {entry.notes && <p className="cad-notes">{entry.notes}</p>}
      {entry.attribution && <p className="cad-attribution">{entry.attribution.text} <a href={entry.attribution.url}>Original design ↗</a></p>}
    </section>
  );
}
