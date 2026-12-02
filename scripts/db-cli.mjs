// Compose DATABASE_URL en mémoire, puis lance la commande reçue en argument.
// But : aucune chaîne « utilisateur:mot-de-passe@hôte » n'existe dans un fichier commité.
// Les identifiants viennent de l'environnement (DB_* ou un DATABASE_URL déjà défini) et ne
// sont transmis qu'au processus fils.
import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

function loadDotEnv() {
  const file = path.join(root, '.env');
  if (!existsSync(file)) return;
  for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
    const match = /^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/.exec(line);
    if (!match) continue;
    const [, key, rawValue] = match;
    if (process.env[key] !== undefined) continue;
    process.env[key] = rawValue.replace(/^(['"])(.*)\1$/, '$2').trim();
  }
}

function buildUrl() {
  const { DB_HOST, DB_PORT, DB_NAME, DB_USERNAME, DB_PASSWORD } = process.env;
  if (!DB_HOST || !DB_NAME || !DB_USERNAME) return null;
  const url = new URL('postgresql://localhost');
  url.hostname = DB_HOST;
  url.port = DB_PORT ?? '5432';
  url.pathname = DB_NAME;
  url.username = DB_USERNAME;
  url.password = DB_PASSWORD ?? '';
  url.searchParams.set('schema', 'public');
  return url.toString();
}

loadDotEnv();
const url = process.env.DATABASE_URL || buildUrl();
if (url) process.env.DATABASE_URL = url;

const [command, ...args] = process.argv.slice(2);
if (!command) {
  console.error('Usage : node scripts/db-cli.mjs <commande> [arguments…]');
  process.exit(1);
}

const result = spawnSync(command, args, {
  cwd: root,
  stdio: 'inherit',
  shell: process.platform === 'win32',
  env: process.env,
});
process.exit(result.status ?? 1);
