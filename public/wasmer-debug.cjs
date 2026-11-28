// Sonde temporaire pour le runtime Node de Wasmer. À supprimer une fois le 500 résolu.
// Chargée avant server.mjs via NODE_OPTIONS=--require=... ; tout est défensif pour ne
// jamais empêcher le démarrage.
const BUILD_TAG = 'diag-2026-11-28-1';

const fs = require('node:fs');
const path = require('node:path');
const Module = require('node:module');

const log = (...a) => console.log('[wasmer-debug]', ...a);
const root = '/app/.next-bundle';
const shared = path.join(root, 'node_modules');

log(BUILD_TAG, 'node', process.version, 'cwd', process.cwd());
log('NODE_PATH=', process.env.NODE_PATH, 'NODE_OPTIONS=', process.env.NODE_OPTIONS);

function showDir(p) {
  try {
    log('dir', p, '->', fs.readdirSync(p).slice(0, 30).join(' '));
  } catch (e) {
    log('dir', p, '-> ERR', e.code);
  }
}

try {
  showDir('/app');
  showDir(root);
  showDir(shared);
  showDir(path.join(shared, 'next'));
  showDir(path.join(shared, 'next', 'dist', 'compiled', 'next-server'));
} catch (e) {
  log('listing error', e && e.message);
}

const target = path.join(shared, 'next', 'dist', 'compiled', 'next-server', 'server.runtime.prod.js');
try {
  const st = fs.statSync(target);
  log('runtime file OK', st.size, 'bytes, mode', (st.mode & 0o777).toString(8));
} catch (e) {
  log('runtime file ERR', e.code);
}

try {
  const resolved = require.resolve('next/dist/compiled/next-server/server.runtime.prod.js', {
    paths: [path.join(root, 'functions', 'index.func')],
  });
  log('resolve OK', resolved);
} catch (e) {
  log('resolve ERR', e.code, String(e.message).split('\n')[0]);
}

// Filet : si la résolution normale échoue, on cherche directement dans le node_modules du bundle.
try {
  const original = Module._resolveFilename;
  Module._resolveFilename = function (request, parent, ...rest) {
    try {
      return original.call(this, request, parent, ...rest);
    } catch (e) {
      if (
        e &&
        e.code === 'MODULE_NOT_FOUND' &&
        typeof request === 'string' &&
        !request.startsWith('.') &&
        !path.isAbsolute(request) &&
        !request.startsWith('node:')
      ) {
        const candidate = path.join(shared, request);
        if (fs.existsSync(candidate)) {
          log('fallback resolution', request, '->', candidate);
          return candidate;
        }
      }
      throw e;
    }
  };
} catch (e) {
  log('hook error', e && e.message);
}