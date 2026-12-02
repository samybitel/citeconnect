import 'server-only';
import type { NextRequest } from 'next/server';
import { prisma } from './db';

const MAX_BUCKET_COUNT = 50_000;
const SWEEP_INTERVAL_MS = 60_000;

type Bucket = { count: number; resetAt: number; limit: number };
const buckets = new Map<string, Bucket>();
let lastSweep = 0;

/**
 * Vide les fenêtres écoulées : sans ça, chaque IP testée laissait une entrée
 * indéfiniment dans la Map (fuite mémoire sur un process qui tourne des semaines).
 */
function sweep(now: number) {
  if (buckets.size < MAX_BUCKET_COUNT && now - lastSweep < SWEEP_INTERVAL_MS) return;
  lastSweep = now;
  for (const [key, bucket] of buckets) {
    if (bucket.resetAt <= now) buckets.delete(key);
  }
}

function bucket(key: string, limit: number, windowMs: number): Bucket | null {
  const now = Date.now();
  sweep(now);
  const existing = buckets.get(key);
  if (existing && existing.resetAt > now) return existing;
  // Table pleine et rien à purger : on refuse plutot que de laisser filer sans limite.
  if (!existing && buckets.size >= MAX_BUCKET_COUNT) return null;
  return { count: 0, resetAt: now + windowMs, limit };
}

/** Consomme un point ; au-delà de la limite, la fenêtre est repoussée à chaque nouvelle tentative. */
export function rateLimit(key: string, limit: number, windowMs: number, weight = 1): boolean {
  const current = bucket(key, limit, windowMs);
  if (!current) return false;
  if (current.count >= current.limit) {
    current.resetAt += windowMs * weight;
    buckets.set(key, current);
    return false;
  }
  current.count += weight;
  buckets.set(key, current);
  return true;
}

/** Même chose sans consommer : permet de ne pénaliser que les tentatives échouées. */
export function isThrottled(key: string, limit: number, windowMs: number) {
  const current = bucket(key, limit, windowMs);
  return !current || current.count >= limit;
}

const IP_V6 = /^[0-9a-fA-F:.]+$/;

function isIp(value: string) {
  if (!value || value.length > 45) return false;
  if (value.includes(':')) return IP_V6.test(value);
  const octets = value.split('.');
  return octets.length === 4 && octets.every((o) => /^\d{1,3}$/.test(o) && Number(o) <= 255);
}

/**
 * Adresse réelle du visiteur.
 * `X-Forwarded-For` est une liste : le client contrôle le premier élément, le proxy
 * frontal (Wasmer) ajoute en dernier l'adresse de la connexion qu'il voit.
 * Prendre le premier élément permettait de choisir son own bucket et donc de
 * contourner entièrement l'anti-brute-force.
 */
export function getClientIp(req: NextRequest | Request) {
  const chain = (req.headers.get('x-forwarded-for') ?? '')
    .split(',')
    .map((entry) => entry.trim())
    .filter(Boolean);
  for (let i = chain.length - 1; i >= 0; i--) {
    if (isIp(chain[i])) return chain[i];
  }
  const real = (req.headers.get('x-real-ip') ?? '').trim();
  if (isIp(real)) return real;
  return 'local';
}

function normalizeHost(value?: string | null) {
  if (!value) return null;
  let host = value.trim().toLowerCase();
  if (!host) return null;
  if (!/^https?:\/\//.test(host)) host = `https://${host}`;
  try {
    const parsed = new URL(host).host;
    return parsed.replace(/:(80|443)$/, '');
  } catch {
    return null;
  }
}

/**
 * Défense CSRF : la requête doit venir de la même origine que celle qui sert le site.
 * Fail closed : sans `Origin` ni `Referer`, on refuse. Un navigateur envoie toujours
 * `Origin` sur POST/PUT/PATCH/DELETE ; son absence signifie un client non standard
 * (curl, script) ou une tentative de contournement.
 */
export function isSameOrigin(req: NextRequest | Request) {
  const requestHost = normalizeHost(req.headers.get('host'));
  if (!requestHost) return false;
  const allowed = new Set<string>([requestHost]);
  const configured = process.env.APP_URL ? normalizeHost(process.env.APP_URL) : null;
  if (configured) allowed.add(configured);
  for (const extra of (process.env.ALLOWED_ORIGINS ?? '').split(',')) {
    const host = normalizeHost(extra);
    if (host) allowed.add(host);
  }
  const source = req.headers.get('origin') ?? req.headers.get('referer');
  if (!source) return false;
  const host = normalizeHost(source);
  return host !== null && allowed.has(host);
}

export async function audit(opts: {
  userId?: string | null;
  action: string;
  entity: string;
  entityId?: string | null;
  ip?: string | null;
  userAgent?: string | null;
  metadata?: Record<string, unknown>;
}) {
  try {
    await prisma.auditLog.create({
      data: {
        userId: opts.userId ?? null,
        action: opts.action,
        entity: opts.entity,
        entityId: opts.entityId ?? null,
        ip: opts.ip ?? null,
        userAgent: opts.userAgent ?? null,
        metadata: (opts.metadata ?? undefined) as never,
      },
    });
  } catch (e) {
    // L'audit ne doit jamais bloquer l'opération métier, mais un journal qui échoue
    // en silence n'est plus un journal : on trace la panne (sans donner de données).
    console.error('[AUDIT] écriture impossible:', (e as Error)?.name ?? 'Erreur');
  }
}
