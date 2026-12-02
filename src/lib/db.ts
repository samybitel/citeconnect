import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import pg from 'pg';
import { autoSeed } from './autoseed';
import { resolvePgPoolConfig, warnAboutTls } from './database-url';

const globalForPrisma = globalThis as unknown as { prisma?: PrismaClient; pgPool?: pg.Pool };

warnAboutTls();

const pool =
  globalForPrisma.pgPool ??
  new pg.Pool({ ...resolvePgPoolConfig(), max: Number(process.env.PG_POOL_MAX ?? 10) });

if (process.env.NODE_ENV !== 'production') globalForPrisma.pgPool = pool;

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient({
    adapter: new PrismaPg(pool),
    log: process.env.NODE_ENV === 'development' ? ['warn', 'error'] : ['error'],
  });

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;

// Le simple fait de toucher la base lance la préparation (catalogue + comptes de démonstration) :
// un hébergeur sans shell ni accès CLI — Wasmer Edge, le paquet deploy/ — n'a donc rien à exécuter
// à la main. autoSeed() ne tourne qu'une fois par processus et ne bloque aucune requête.
autoSeed();