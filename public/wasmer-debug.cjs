// Sonde temporaire pour le runtime Node de Wasmer. À supprimer une fois le site vérifié.
// Chargée avant server.mjs via NODE_OPTIONS=--require=... ; tout est défensif pour ne
// jamais empêcher le démarrage.
const BUILD_TAG = 'diag-2026-11-28-4';

const fs = require('node:fs');
const path = require('node:path');

const log = (...a) => console.log('[wasmer-debug]', ...a);
const root = path.resolve(__dirname, '..');
const funcDir = path.join(root, 'functions', 'index.func');

log(BUILD_TAG, 'node', process.version, 'cwd', process.cwd());

function showDir(p) {
  try {
    log('dir', p, '->', fs.readdirSync(p).slice(0, 30).join(' '));
  } catch (e) {
    log('dir', p, '-> ERR', e.code);
  }
}

showDir(root);
showDir(path.join(root, 'node_modules'));
showDir(funcDir);
showDir(path.join(funcDir, '.next'));

for (const rel of [
  'node_modules/next/dist/compiled/next-server/server.runtime.prod.js',
  'functions/index.func/.next/BUILD_ID',
  'functions/index.func/.next/server/app/page.js',
  'node_modules/.prisma/client/query_compiler_bg.wasm',
]) {
  const p = path.join(root, rel);
  try {
    log('file OK', rel, fs.statSync(p).size, 'bytes');
  } catch (e) {
    log('file ERR', rel, e.code);
  }
}

try {
  log('resolve OK', require.resolve('next/dist/compiled/next-server/server.runtime.prod.js', {
    paths: [funcDir],
  }));
} catch (e) {
  log('resolve ERR', e.code, String(e.message).split('\n')[0]);
}