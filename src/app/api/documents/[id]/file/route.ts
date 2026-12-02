import type { NextRequest } from 'next/server';
import { prisma } from '@/lib/db';
import { apiUser } from '@/lib/auth';
import { readDocument } from '@/lib/storage';
import { ApiError, route, unauthorized } from '@/lib/api';

export const runtime = 'nodejs';

/** En-tête d'attachement : le nom vient de l'utilisateur, on ne le colle pas brut. */
function disposition(doc: { fileName: string; mimeType: string }) {
  const ascii = doc.fileName.replace(/[^\x20-\x7e]/g, '').replace(/["\\]/g, '').slice(0, 80) || 'document';
  return `inline; filename="${ascii}"; filename*=UTF-8''${encodeURIComponent(doc.fileName)}`;
}

export async function GET(_req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  return route(async () => {
    const user = await apiUser();
    if (!user) return unauthorized();
    const { id } = await params;
    const doc = await prisma.document.findFirst({ where: { id, userId: user.id } });
    if (!doc) throw new ApiError(404, 'Document introuvable.');
    const buf = await readDocument(user.id, doc.storedName);
    return new Response(new Uint8Array(buf), {
      headers: {
        'Content-Type': doc.mimeType,
        'Content-Disposition': disposition(doc),
        // Node envoie le corps en chunked : un Content-Length annonce ici serait retire.
        'Cache-Control': 'private, no-store',
        'X-Content-Type-Options': 'nosniff',
        // Ces deux en-têtes remplacent les valeurs par défaut de route() : la page de
        // l'utilisateur encadre son propre document (aperçu PDF), le DENY global le cassait.
        'X-Frame-Options': 'SAMEORIGIN',
        'Content-Security-Policy': "default-src 'none'; frame-ancestors 'self'; base-uri 'none'",
      },
    });
  });
}
