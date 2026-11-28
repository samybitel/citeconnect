// Wasmer (next-bundle) remplit .next-bundle/node_modules en recopiant les fichiers listés
// dans .next/next-server.js.nft.json. Next n'y trace pas ces deux runtimes, que le lanceur
// Vercel charge pourtant au démarrage : sans eux, pages dynamiques et routes API renvoient
// 500 MODULE_NOT_FOUND alors que les pages prerendues fonctionnent.
import fs from 'node:fs';
import path from 'node:path';

const tracePath = path.join('.next', 'next-server.js.nft.json');
const runtimeDir = path.join('node_modules', 'next', 'dist', 'compiled', 'next-server');
const needed = ['server.runtime.prod.js', 'app-route.runtime.prod.js'];

const trace = JSON.parse(fs.readFileSync(tracePath, 'utf8'));
const present = new Set(trace.files);
const added = [];

for (const name of needed) {
  const entry = `../${runtimeDir.split(path.sep).join('/')}/${name}`;
  if (!present.has(entry)) {
    trace.files.push(entry);
    added.push(name);
  }
}

fs.writeFileSync(tracePath, `${JSON.stringify(trace)}\n`);
console.log(`fix-wasmer-trace : ${added.length ? added.join(', ') : 'déjà complet'}`);