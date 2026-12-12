// Export any MEMO model for the viewer.
//
//   node viewer/export.mjs [--out <folder>] <model-folder> [<model-folder> ...]
//
// Reads each model the way meMO Architect does (buildProjectSnapshot from
// @memoarchitect/tools) and writes viewer/models/<name>.js, then rewrites
// viewer/models/index.js so the viewer lists every exported model. The export
// knows nothing about a particular model: it keeps the elements, their
// containment, layers and documentation, the relationships between them, and
// the model's own views and viewpoints.
import { mkdirSync, readdirSync, writeFileSync } from 'node:fs';
import { basename, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildProjectSnapshot } from '@memoarchitect/tools';

const here = dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const outAt = args.indexOf('--out');
const outDir = outAt >= 0 ? resolve(args.splice(outAt, 2)[1]) : resolve(here, 'models');
mkdirSync(outDir, { recursive: true });

// Attributes that only restate identity or tooling and add nothing for a reader.
const NOISE = /^(usageType|isReference|label|providedId|selectionQuery\..*|expose|viewpointDefinition)$/;
const plainValue = v => String(v).replace(/^[A-Za-z]+Kind::/, '').replace(/^"|"$/g, '');

async function exportModel(dir) {
    const root = resolve(dir);
    const snapshot = await buildProjectSnapshot(root);
    const { elements, relationships, diagrams = [], viewpoints = [] } = snapshot.model;
    const all = Object.values(elements);

    // Ports are connection points, not things a reader looks up: a relationship
    // that ends on a port is shown on the port's owner.
    const isPort = e => e.construct === 'port';
    const ownerOf = id => { let e = elements[id]; while (e && isPort(e)) e = elements[e.owner]; return e?.id; };

    // A usage typed by one of the model's own definitions, with nothing inside
    // it, is the same thing as that definition: show the definition once.
    const defs = new Map(all.filter(e => e.isDefinition).map(e => [e.shortName, e.id]));
    const hasChildren = new Set(all.map(e => e.owner));
    const alias = new Map();
    for (const e of all) {
        const def = defs.get(e.attributes?.usageType);
        if (!e.isDefinition && def && def !== e.id && !hasChildren.has(e.id)) alias.set(e.id, def);
    }
    const canon = id => alias.get(ownerOf(id)) ?? ownerOf(id);
    const kept = all.filter(e => !isPort(e) && !alias.has(e.id));
    const keptIds = new Set(kept.map(e => e.id));

    const element = e => {
        const a = {};
        for (const [k, v] of Object.entries(e.attributes ?? {})) {
            if (!NOISE.test(k) && v !== '' && v != null && typeof v !== 'object') a[k] = plainValue(v);
        }
        const text = e.doc || e.attributes?.responsibility || e.attributes?.shortDescription
            || e.attributes?.systemBoundaryDescription || e.attributes?.description || '';
        return {
            id: e.id,
            name: e.name || e.attributes?.label || e.shortName,
            kind: e.kind,
            construct: e.construct,
            layer: e.layer || 'unknown',
            owner: keptIds.has(e.owner) ? e.owner : null,
            text: plainValue(text),
            ref: e.displayId || e.attributes?.providedId || '',
            file: e.file,
            def: Boolean(e.isDefinition),
            attrs: a,
        };
    };

    const seen = new Set();
    const rels = [];
    for (const r of relationships) {
        const kind = r.kind ?? r.type;
        if (kind === 'composes') continue; // containment is already the owner
        const s = canon(r.sourcePortId ?? r.sourceId), t = canon(r.targetPortId ?? r.targetId);
        if (!keptIds.has(s) || !keptIds.has(t) || s === t) continue;
        const key = `${kind}|${s}|${t}`;
        if (seen.has(key)) continue;
        seen.add(key);
        rels.push({ kind, source: s, target: t, name: r.named ? r.shortName : '' });
    }

    const binding = all.find(e => e.kind === 'ModelMethodBinding');
    const name = binding?.attributes?.modelName?.replace(/^"|"$/g, '') || snapshot.config?.name || basename(root);
    const slug = (snapshot.config?.name || basename(root)).replace(/[^A-Za-z0-9]+/g, '-').toLowerCase();
    const v = snapshot.validation ?? {};
    const data = {
        format: 'memo-viewer/1',
        slug,
        name,
        generatedAt: new Date().toISOString(),
        validation: { errors: v.errors?.length ?? 0, warnings: v.warnings?.length ?? 0 },
        elements: kept.map(element),
        relationships: rels,
        viewpoints: viewpoints.map(p => ({ id: p.id, name: p.name ?? p.id, description: p.description ?? '' })),
        views: diagrams.map(d => ({
            id: d.elementId ?? d.id, name: d.name, description: d.description ?? '',
            viewpoint: d.viewpointId ?? '', kind: d.viewKind ?? d.diagramType ?? '',
            elements: [...new Set((d.elementIds ?? []).map(canon))].filter(id => keptIds.has(id)),
        })),
    };
    const file = resolve(outDir, `${slug}.js`);
    writeFileSync(file, `// Exported by viewer/export.mjs from ${basename(root)}. Do not edit.\n(window.MEMO_MODELS = window.MEMO_MODELS || {})[${JSON.stringify(slug)}] = ${JSON.stringify(data)};\n`);
    console.log(`${name}: ${data.elements.length} elements, ${rels.length} relationships, ${data.views.length} views -> ${file}`);
}

const dirs = args;
if (!dirs.length) {
    console.error('Usage: node viewer/export.mjs <model-folder> [<model-folder> ...]');
    process.exit(1);
}
for (const dir of dirs) await exportModel(dir);

// The viewer loads models/index.js, which loads every exported model.
const files = readdirSync(outDir).filter(f => f.endsWith('.js') && f !== 'index.js').sort();
writeFileSync(resolve(outDir, 'index.js'),
    `// Generated by viewer/export.mjs: the exported models the viewer lists.\n` +
    files.map(f => `document.write('<script src="models/${f}"><\\/script>');`).join('\n') + '\n');
