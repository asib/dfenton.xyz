import type { CadEntry } from '../../misc';

// Slicer projects of the default model, which don't follow parameter edits, so
// each link says it's for the defaults.
export default function PrintProjectLinks({ entry }: { entry: CadEntry & { href: string } }) {
  return <>{entry.printProjects?.map(project =>
    <a key={project.file} href={`${entry.href}${project.file}`} download title="A Bambu Studio project of the default settings">
      {project.label} (3MF, defaults) ↓</a>)}</>;
}
