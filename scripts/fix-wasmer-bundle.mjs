// Wasmer retire du paquet final tout dossier nommé « node_modules » : le build remplit
// bien .next-bundle/node_modules, mais le runtime ne reçoit que builds.json, config.json,
// functions/, server.mjs et static/. Le lanceur Vercel échoue donc sur son premier require.
// On recopie les dépendances tracées dans public/_nm : Next les verse dans static/_nm,
// qui survit à l'empaquetage, et app.yaml pointe NODE_PATH dessus.
import fs from 'node:fs';
import path from 'node:path';

const nextDir = '.next';
const outDir = path.join('public', '_nm');

// Next ne trace pas les deux runtimes que le lanceur charge au démarrage.
const tracePath = path.join(nextDir, 'next-server.js.nft.json');
const runtimePrefix = '../node_modules/next/dist/compiled/next-server/';
const needed = ['server.runtime.prod.js', 'app-route.runtime.prod.js'];

const trace = JSON.parse(fs.readFileSync(tracePath, 'utf8'));
const present = new Set(trace.files);
const added = [];
for (const name of needed) {
  const entry = runtimePrefix + name;
  if (!present.has(entry)) {
    trace.files.push(entry);
    added.push(name);
  }
}
fs.writeFileSync(tracePath, `${JSON.stringify(trace)}\n`);
console.log(`fix-wasmer-bundle : trace ${added.length ? added.join(', ') : 'déjà complète'}`);

const traced = new Set();
(function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walk(full);
    } else if (entry.name.endsWith('.nft.json')) {
      const base = path.dirname(full);
      const json = JSON.parse(fs.readFileSync(full, 'utf8'));
      for (const rel of json.files || []) {
        const normalized = path
          .relative(process.cwd(), path.resolve(base, rel))
          .split(path.sep)
          .join('/');
        if (normalized.startsWith('node_modules/')) traced.add(normalized);
      }
    }
  }
})(nextDir);

// Les binaires natifs ne peuvent pas s'exécuter sur Wasmer : inutile de les embarquer.
const isNative = (rel) =>
  /\.(node|exe|dll|dylib|so)$/.test(rel) || rel.startsWith('node_modules/@img/');

const kept = new Set();
for (const rel of traced) {
  if (isNative(rel)) continue;
  kept.add(rel);
  // Node lit le package.json du paquet pour résoudre « main » et « exports ».
  const parts = rel.split('/');
  const pkgDir = parts[1].startsWith('@')
    ? parts.slice(0, 3).join('/')
    : parts.slice(0, 2).join('/');
  kept.add(`${pkgDir}/package.json`);
}

fs.rmSync(outDir, { recursive: true, force: true });
let copied = 0;
let bytes = 0;
for (const rel of kept) {
  const source = rel.split('/').join(path.sep);
  if (!fs.existsSync(source)) continue;
  const target = path.join(outDir, ...rel.split('/').slice(1));
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.copyFileSync(source, target);
  copied += 1;
  bytes += fs.statSync(target).size;
}
console.log(
  `fix-wasmer-bundle : ${copied} fichiers, ${(bytes / 1048576).toFixed(1)} Mo -> ${outDir}`,
);