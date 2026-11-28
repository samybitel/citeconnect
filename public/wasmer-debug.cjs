// Sonde temporaire pour le runtime Node de Wasmer. À supprimer une fois le 500 résolu.
// Chargée avant server.mjs via NODE_OPTIONS=--require=... ; tout est défensif pour ne
// jamais empêcher le démarrage.
const BUILD_TAG = 'diag-2026-11-28-3';

const fs = require('node:fs');
const path = require('node:path');
const Module = require('node:module');
const { pathToFileURL } = require('node:url');

const log = (...a) => console.log('[wasmer-debug]', ...a);
const root = path.resolve(__dirname, '..');
const shared = path.join(root, 'static', '_nm');

log(BUILD_TAG, 'node', process.version, 'cwd', process.cwd());
log('NODE_PATH=', process.env.NODE_PATH);

function showDir(p) {
  try {
    log('dir', p, '->', fs.readdirSync(p).slice(0, 30).join(' '));
  } catch (e) {
    log('dir', p, '-> ERR', e.code);
  }
}

showDir(root);
showDir(shared);

// Wasmer supprime tout dossier « node_modules » du paquet. NODE_PATH couvre require(),
// mais pas import() : on tente donc de recréer le lien, et sinon on hook la résolution ESM.
const link = path.join(root, 'node_modules');
if (process.env.CC_NM_LINK !== '0' && !fs.existsSync(link)) {
  try {
    fs.symlinkSync(shared, link, 'junction');
    log('node_modules link OK ->', shared);
  } catch (e) {
    log('node_modules link ERR', e.code, String(e.message).split('\n')[0]);
  }
}

try {
  let inFallback = false;
  Module.registerHooks({
    resolve(specifier, context, nextResolve) {
      try {
        return nextResolve(specifier, context);
      } catch (e) {
        if (
          inFallback ||
          typeof specifier !== 'string' ||
          specifier.startsWith('.') ||
          specifier.startsWith('node:') ||
          path.isAbsolute(specifier) ||
          /^[a-z]+:/.test(specifier)
        ) {
          throw e;
        }
        inFallback = true;
        try {
          const resolved = require.resolve(specifier);
          log('esm fallback', specifier, '->', resolved);
          return { url: pathToFileURL(resolved).href, shortCircuit: true };
        } catch {
          log('resolve miss', specifier, 'from', context.parentURL);
          throw e;
        } finally {
          inFallback = false;
        }
      }
    },
  });
  log('esm hook installed');
} catch (e) {
  log('esm hook ERR', String(e.message).split('\n')[0]);
}

try {
  const resolved = require.resolve('next/dist/compiled/next-server/server.runtime.prod.js', {
    paths: [path.join(root, 'functions', 'index.func')],
  });
  log('resolve OK', resolved);
} catch (e) {
  log('resolve ERR', e.code, String(e.message).split('\n')[0]);
}