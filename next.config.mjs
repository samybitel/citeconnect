/** @type {import('next').NextConfig} */
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const projectDir = path.dirname(fileURLToPath(import.meta.url));

const staticHeaders = [
  { key: 'X-Content-Type-Options', value: 'nosniff' },
  { key: 'Cross-Origin-Resource-Policy', value: 'same-origin' },
];

const nextConfig = {
  reactStrictMode: true,
  // Le bandeau X-Powered-By n'apporte rien et renseigne l'attaquant sur la pile.
  poweredByHeader: false,
  // Build autonome : .next/standalone ne contient que les fichiers réellement
  // importés par le serveur, au lieu de node_modules en entier.
  output: 'standalone',
  // Sans ça Next prend le dossier parent (qui a son propre package-lock) comme racine
  // et fabrique .next/standalone/citeconnect-site/... au lieu d'une racine plate.
  outputFileTracingRoot: projectDir,
  serverExternalPackages: ['@prisma/client', '@prisma/adapter-pg', 'pg', 'bcryptjs'],
  // Next trace le .js du moteur Prisma mais oublie le .wasm : sans cette inclusion le
  // build standalone plante sur chaque requête (ENOENT query_compiler_bg.wasm).
  outputFileTracingIncludes: {
    '/**': [
      './node_modules/.prisma/client/**',
      // Wasmer (next-bundle) copie .next/next-server.js.nft.json dans son bundle, et son
      // lanceur exige ce runtime que Next ne trace pas : sans lui, toute route dynamique
      // renvoie 500 MODULE_NOT_FOUND alors que les pages statiques fonctionnent.
      './node_modules/next/dist/compiled/next-server/server.runtime.prod.js',
    ],
  },
  eslint: { ignoreDuringBuilds: true },
  typescript: { ignoreBuildErrors: false },
  async headers() {
    // Les pages (CSP à nonce) et l'API (en-têtes applicatifs) sont couvertes ailleurs :
    // middleware.ts pour le HTML, route() dans lib/api.ts pour /api.
    return [
      { source: '/_next/static/:path*', headers: staticHeaders },
      { source: '/favicon.ico', headers: staticHeaders },
    ];
  },
};

export default nextConfig;