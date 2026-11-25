import type { NextRequest } from 'next/server';
import { mkdir, readFile, unlink, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { prisma } from '@/lib/db';
import { apiUser } from '@/lib/auth';
import { audit, getClientIp, isSameOrigin, rateLimit } from '@/lib/security';
import { ApiError, ok, route, unauthorized } from '@/lib/api';

export const runtime = 'nodejs';

const STORAGE_DIR = path.resolve(process.env.STORAGE_DIR ?? './storage');
const AVATAR_DIR = path.join(STORAGE_DIR, 'avatars');
const MIME: Record<string, string> = { '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml' };
const ALLOWED = ['image/png', 'image/jpeg', 'image/webp'];
const MAX = 4 * 1024 * 1024;

function hasImageSignature(type: string, data: Buffer) {
  if (type === 'image/png') {
    return data.length >= 8 && data.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
  }
  if (type === 'image/jpeg') {
    return data.length >= 3 && data[0] === 0xff && data[1] === 0xd8 && data[2] === 0xff;
  }
  return data.length >= 12 && data.subarray(0, 4).toString('ascii') === 'RIFF' && data.subarray(8, 12).toString('ascii') === 'WEBP';
}

export async function GET() {
  return route(async () => {
    const user = await apiUser();
    if (!user) return unauthorized();
    if (!user.avatarPath) throw new ApiError(404, 'Aucune photo de profil.');
    const target = path.resolve(STORAGE_DIR, user.avatarPath);
    if (!target.startsWith(AVATAR_DIR)) throw new ApiError(400, 'Chemin invalide.');
    const buf = await readFile(target);
    const ext = path.extname(target).toLowerCase();
    return new Response(new Uint8Array(buf), {
      headers: {
        'Content-Type': MIME[ext] ?? 'application/octet-stream',
        'Cache-Control': 'private, max-age=60',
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

    const form = await req.formData();
    const file = form.get('file');
    if (!(file instanceof File)) throw new ApiError(400, 'Fichier manquant.');
    if (!ALLOWED.includes(file.type)) throw new ApiError(400, 'Format accepté : PNG, JPEG ou WebP.');
    if (file.size > MAX) throw new ApiError(400, 'Image trop lourde (4 Mo maximum).');

    const ext = file.type === 'image/png' ? '.png' : file.type === 'image/webp' ? '.webp' : '.jpg';
    const rel = path.join('avatars', `${user.id}${ext}`);
    const buf = Buffer.from(await file.arrayBuffer());
    if (!hasImageSignature(file.type, buf)) {
      throw new ApiError(400, 'Le contenu du fichier ne correspond pas à une image PNG, JPEG ou WebP.');
    }
    await mkdir(AVATAR_DIR, { recursive: true });
    await writeFile(path.join(STORAGE_DIR, rel), buf);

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