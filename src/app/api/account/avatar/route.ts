import type { NextRequest } from 'next/server';
import { mkdir, readFile, unlink, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { prisma } from '@/lib/db';
import { apiUser } from '@/lib/auth';
import { audit, getClientIp, isSameOrigin, rateLimit } from '@/lib/security';
import { stripMetadata } from '@/lib/images';
import { sniffDoc } from '@/lib/storage';
import { ApiError, ok, route, unauthorized, parseForm } from '@/lib/api';

export const runtime = 'nodejs';

const STORAGE_DIR = path.resolve(process.env.STORAGE_DIR ?? './storage');
const AVATAR_DIR = path.join(STORAGE_DIR, 'avatars');
const MIME: Record<string, string> = { 'image/png': 'image/png', 'image/jpeg': 'image/jpeg', 'image/webp': 'image/webp' };
const MAX = 4 * 1024 * 1024;

export async function GET() {
  return route(async () => {
    const user = await apiUser();
    if (!user) return unauthorized();
    if (!user.avatarPath) throw new ApiError(404, 'Aucune photo de profil.');
    // Le séparateur est obligatoire : sans lui, « ../avatars-evil/x.png » passait.
    const target = path.resolve(STORAGE_DIR, user.avatarPath);
    if (target !== AVATAR_DIR && !target.startsWith(AVATAR_DIR + path.sep)) {
      throw new ApiError(400, 'Chemin invalide.');
    }
    const buf = await readFile(target);
    const mime = MIME[sniffDoc(buf) ?? ''] ?? 'application/octet-stream';
    return new Response(new Uint8Array(buf), {
      headers: {
        'Content-Type': mime,
        // Photo de profil = donnée personnelle : pas de mise en cache partagée.
        'Cache-Control': 'private, no-store',
        'X-Content-Type-Options': 'nosniff',
      },
    });
  });
}

export async function POST(req: NextRequest) {
  return route(async () => {
    if (!isSameOrigin(req)) throw new ApiError(403, 'Origine de requête invalide.');
    const user = await apiUser();
    if (!user) return unauthorized();
    if (!rateLimit(`avatar:${user.id}:${getClientIp(req)}`, 10, 60 * 60 * 1000)) {
      throw new ApiError(429, 'Trop d’envois de photos. Réessayez plus tard.');
    }

    const form = await parseForm(req);
    const file = form.get('file');
    if (!(file instanceof File)) throw new ApiError(400, 'Fichier manquant.');
    if (!(file.type in MIME)) throw new ApiError(400, 'Format accepté : PNG, JPEG ou WebP.');
    if (file.size > MAX) throw new ApiError(400, 'Image trop lourde (4 Mo maximum).');

    const buffer = Buffer.from(await file.arrayBuffer());
    // Un SVG est du XML que le navigateur sait rendre : il est donc exclu, et le contenu
    // doit correspondre au format annoncé.
    if (sniffDoc(buffer) !== file.type) throw new ApiError(400, 'Le contenu du fichier ne correspond pas au format annoncé.');
    const cleaned = stripMetadata(buffer);

    const ext = file.type === 'image/png' ? '.png' : file.type === 'image/webp' ? '.webp' : '.jpg';
    const rel = path.join('avatars', `${user.id}${ext}`);
    await mkdir(AVATAR_DIR, { recursive: true });
    await writeFile(path.resolve(STORAGE_DIR, rel), cleaned);

    if (user.avatarPath && user.avatarPath !== rel) {
      try {
        await unlink(path.resolve(STORAGE_DIR, user.avatarPath));
      } catch {
        // ancien fichier absent
      }
    }

    await prisma.user.update({ where: { id: user.id }, data: { avatarPath: rel } });
    await audit({ userId: user.id, action: 'AVATAR_UPDATED', entity: 'User', entityId: user.id, ip: getClientIp(req) });
    return ok({ avatarPath: rel });
  });
}
