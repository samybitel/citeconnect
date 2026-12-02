import 'server-only';
import { cache } from 'react';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import bcrypt from 'bcryptjs';
import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';
import { prisma } from './db';

const COOKIE_NAME = process.env.SESSION_COOKIE_NAME ?? 'cc_session';
const TTL_DAYS = Number(process.env.SESSION_TTL_DAYS ?? '7');
// Durée de vie du cookie : borne haute absolue. La session meurt dès que `expiresAt`
// est dépassé en base, et cette date est repoussée à chaque visite (glissant).
const ABSOLUTE_DAYS = Number(process.env.SESSION_ABSOLUTE_DAYS ?? '30');
const SLIDE_GRACE_MS = 10 * 60 * 1000;
const ROUNDS = Number(process.env.BCRYPT_ROUNDS ?? '12');

/**
 * La base ne stocke jamais le token reçu par le navigateur, seulement son empreinte.
 * Vol de la table `Session` (ou dump de sauvegarde) ne donne donc pas de session valide.
 */
export function sessionKey(token: string) {
  return createHash('sha256').update(token).digest('hex');
}

/** Cookie sécurisé uniquement si l'app est servie en HTTPS (sinon login cassé en HTTP). */
function cookieSecure() {
  const url = process.env.APP_URL ?? '';
  if (url) return url.startsWith('https://');
  return process.env.NODE_ENV === 'production';
}

export function hashPassword(password: string) {
  return bcrypt.hash(password, ROUNDS);
}

export async function verifyPassword(password: string, hash: string) {
  return bcrypt.compare(password, hash);
}

function sessionExpiry() {
  return new Date(Date.now() + TTL_DAYS * 24 * 60 * 60 * 1000);
}

function cookieExpiry() {
  return new Date(Date.now() + ABSOLUTE_DAYS * 24 * 60 * 60 * 1000);
}

let lastPurge = 0;

/** Les sessions échues ne servent à rien : purge périodique, au plus une fois par heure. */
async function purgeExpired() {
  const now = Date.now();
  if (now - lastPurge < 60 * 60 * 1000) return;
  lastPurge = now;
  try {
    await prisma.session.deleteMany({ where: { expiresAt: { lt: new Date(now) } } });
  } catch (e) {
    console.error('[AUTH] purge impossible:', (e as Error)?.name ?? 'Erreur');
  }
}

async function setSessionCookie(token: string, expires: Date) {
  const store = await cookies();
  store.set(COOKIE_NAME, token, {
    httpOnly: true,
    sameSite: 'lax',
    secure: cookieSecure(),
    path: '/',
    expires,
  });
}

async function clearSessionCookie() {
  const store = await cookies();
  store.set(COOKIE_NAME, '', {
    httpOnly: true,
    sameSite: 'lax',
    secure: cookieSecure(),
    path: '/',
    maxAge: 0,
  });
}

export async function createSession(
  userId: string,
  meta: { userAgent?: string | null; ip?: string | null } = {},
) {
  const token = randomBytes(32).toString('hex');
  await prisma.session.create({
    data: {
      id: sessionKey(token),
      userId,
      expiresAt: sessionExpiry(),
      userAgent: meta.userAgent ?? undefined,
      ip: meta.ip ?? undefined,
    },
  });
  await setSessionCookie(token, cookieExpiry());
  void purgeExpired();
  return token;
}

export async function destroySession() {
  const store = await cookies();
  const token = store.get(COOKIE_NAME)?.value;
  if (token) {
    await prisma.session.deleteMany({ where: { id: sessionKey(token) } });
  }
  await clearSessionCookie();
}

export async function destroyAllSessions(userId: string, exceptToken?: string) {
  await prisma.session.deleteMany({
    where: { userId, ...(exceptToken ? { id: { not: sessionKey(exceptToken) } } : {}) },
  });
}

export async function getSessionToken() {
  const store = await cookies();
  return store.get(COOKIE_NAME)?.value ?? null;
}

/** Utilisateur courant (ou null). Mis en cache pour la durée de la requête. */
export const getSessionUser = cache(async () => {
  const token = await getSessionToken();
  if (!token) return null;
  const key = sessionKey(token);
  const session = await prisma.session.findUnique({
    where: { id: key },
    include: { user: { include: { address: true } } },
  });
  if (!session) return null;
  const now = Date.now();
  if (session.expiresAt.getTime() < now) {
    await prisma.session.deleteMany({ where: { id: key } });
    return null;
  }
  // Session glissante : tant que l'utilisateur vient, il n'a pas à se reconnecter ;
  // après TTL_DAYS sans activité, la session tombe même si le cookie est encore là.
  if (session.expiresAt.getTime() - now < TTL_DAYS * 24 * 60 * 60 * 1000 - SLIDE_GRACE_MS) {
    void prisma.session
      .update({ where: { id: key }, data: { expiresAt: sessionExpiry() } })
      .catch(() => undefined);
  }
  return session.user;
});

export type SessionUser = NonNullable<Awaited<ReturnType<typeof getSessionUser>>>;

/** Pour les pages serveur : redirige vers /login si non connecté. */
export async function requireUser() {
  const user = await getSessionUser();
  if (!user) redirect('/login');
  return user;
}

/** Pour les routes API : renvoie l'utilisateur ou null (gérer 401 côté route). */
export async function apiUser() {
  return getSessionUser();
}

export function safeEqual(a: string, b: string) {
  const ba = Buffer.from(a);
  const bb = Buffer.from(b);
  if (ba.length !== bb.length) return false;
  return timingSafeEqual(ba, bb);
}