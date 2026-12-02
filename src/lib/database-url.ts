import type { PoolConfig } from 'pg';

/**
 * Paramètres du pool PostgreSQL. Le mot de passe n'est jamais collé dans une URL :
 * il circule dans un champ séparé, que le driver `pg` sait envoyer tel quel.
 * - Local / Docker : DB_HOST / DB_PORT / DB_NAME / DB_USERNAME / DB_PASSWORD (ou DATABASE_URL).
 * - Wasmer Edge : la base managée injecte ces cinq variables DB_*.
 */

export type TlsMode = 'verify' | 'accept-invalid' | 'off';

/** Hôte joignable sans passer par le réseau : le chiffrement n'a rien à protéger. */
function isLocalHost(host: string) {
  const h = host.trim().toLowerCase();
  if (h === '' || h === 'localhost' || h === '::1' || h.startsWith('127.')) return true;
  return h.startsWith('10.') || h.startsWith('192.168.') || /^172\.(1[6-9]|2\d|3[01])\./.test(h);
}

/**
 * `verify` : chiffrement + contrôle du certificat (comportement recommandé).
 * `accept-invalid` : chiffrement seul, sans contrôle de la chaîne de confiance. Utilisé
 * uniquement quand l'hébergeur signe sa base avec une autorité privée non publiée — c'est le
 * cas de la base managée de Wasmer Edge (docs.wasmer.io → Edge → Databases) ; sinon chaque
 * connexion échoue sur `unable to verify the first certificate`.
 * `off` : pas de TLS, réservé à une base sur la même machine ou un réseau privé de conteneurs.
 * `DB_TLS` prend toujours le pas sur l'automatisme.
 */
export function tlsMode(host = process.env.DB_HOST ?? ''): TlsMode {
  const configured = (process.env.DB_TLS ?? '').trim().toLowerCase();
  if (configured === 'disable' || configured === 'off') return 'off';
  if (configured === 'verify' || configured === 'accept-invalid') return configured;
  return isLocalHost(host) ? 'off' : 'verify';
}

/** Traduit l'option `ssl` attendue par le driver `pg`. */
function sslOption(mode: TlsMode) {
  return mode === 'off' ? undefined : { rejectUnauthorized: mode === 'verify' };
}

/**
 * `sslmode`, `sslaccept` et `schema` sont propres à Prisma : le driver `pg` les ignore ou les
 * refuse. Une URL qui porte `sslmode` impose son propre réglage TLS.
 */
function fromConnectionString(raw: string): PoolConfig {
  const url = new URL(raw);
  const sslmode = url.searchParams.get('sslmode');
  for (const key of ['sslmode', 'sslaccept', 'schema']) url.searchParams.delete(key);

  const mode: TlsMode = !sslmode
    ? tlsMode(url.hostname)
    : sslmode === 'disable'
      ? 'off'
      : sslmode === 'no-verify'
        ? 'accept-invalid'
        : 'verify';

  return { connectionString: url.toString(), ssl: sslOption(mode) };
}

export function resolvePgPoolConfig(): PoolConfig {
  const explicit = process.env.DATABASE_URL;
  if (explicit) return fromConnectionString(explicit);

  const { DB_HOST, DB_PORT, DB_NAME, DB_USERNAME, DB_PASSWORD } = process.env;
  if (DB_HOST && DB_NAME && DB_USERNAME) {
    const mode = tlsMode(DB_HOST);
    return {
      host: DB_HOST,
      port: Number(DB_PORT ?? 5432),
      database: DB_NAME,
      user: DB_USERNAME,
      password: DB_PASSWORD ?? '',
      ssl: sslOption(mode),
    };
  }

  // Repli inoffensif (build sans base) : aucune connexion n'est ouverte à ce stade.
  return { host: 'localhost', port: 5432, database: 'citeconnect' };
}

/**
 * Alerte au démarrage quand une base située ailleurs que sur la machine est jointe en clair.
 * Silencieuse en local, et sur Wasmer Edge où `DB_TLS` est délibérément `accept-invalid`.
 */
export function warnAboutTls(): void {
  const host = process.env.DB_HOST ?? '';
  if (!host || isLocalHost(host)) return;
  if (tlsMode(host) === 'off') {
    console.warn(
      `CiteConnect : connexion à la base « ${host} » non chiffrée (DB_TLS=off). ` +
        'Renseigne DB_TLS=verify si cette base est sur une autre machine.',
    );
  }
}
