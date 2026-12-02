import type { NextRequest } from 'next/server';
import { prisma } from '@/lib/db';
import { apiUser } from '@/lib/auth';
import { audit, getClientIp, isSameOrigin } from '@/lib/security';
import { notify } from '@/lib/notifications';
import { deleteDocument } from '@/lib/storage';
import { hideDocNumber, readDocUpload } from '@/lib/uploads';
import { ApiError, ok, route, unauthorized, parseForm } from '@/lib/api';

export const runtime = 'nodejs';

export async function POST(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  return route(async () => {
    if (!isSameOrigin(req)) throw new ApiError(403, 'Origine de requête invalide.');
    const user = await apiUser();
    if (!user) return unauthorized();
    const { id } = await params;
    const doc = await prisma.document.findFirst({ where: { id, userId: user.id } });
    if (!doc) throw new ApiError(404, 'Document introuvable.');

    const form = await parseForm(req);
    const upload = await readDocUpload(user.id, form);

    // On écrit le nouveau fichier, on bascule l'enregistrement, puis on purge l'ancien :
    // dans cet ordre, un échec au milieu laisse au pire un fichier orphelin sur le disque,
    // jamais un document référencé alors qu'il n'existe plus.
    const updated = await prisma.document.update({
      where: { id: doc.id },
      data: {
        fileName: upload.fileName,
        storedName: upload.storedName,
        mimeType: upload.mimeType,
        size: upload.size,
        status: 'PENDING',
      },
    });
    if (updated.storedName !== doc.storedName) await deleteDocument(user.id, doc.storedName);

    await audit({ userId: user.id, action: 'DOCUMENT_REPLACED', entity: 'Document', entityId: doc.id, ip: getClientIp(req) });
    await notify(user.id, 'SYSTEM', 'Document remplacé', `Le document « ${doc.label} » a été remplacé et repasse en vérification.`, '/account/documents');
    return ok({ document: hideDocNumber(updated) });
  });
}
