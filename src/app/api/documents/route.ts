import type { NextRequest } from 'next/server';
import { prisma } from '@/lib/db';
import { apiUser } from '@/lib/auth';
import { audit, getClientIp, isSameOrigin } from '@/lib/security';
import { notify } from '@/lib/notifications';
import { hideDocNumber, readDocUpload } from '@/lib/uploads';
import { documentMetaSchema } from '@/lib/validation';
import { ApiError, ok, route, unauthorized, validate, parseForm } from '@/lib/api';

export const runtime = 'nodejs';

export async function GET() {
  return route(async () => {
    const user = await apiUser();
    if (!user) return unauthorized();
    const documents = await prisma.document.findMany({ where: { userId: user.id }, orderBy: { createdAt: 'desc' } });
    return ok({ documents: documents.map(hideDocNumber) });
  });
}

export async function POST(req: NextRequest) {
  return route(async () => {
    if (!isSameOrigin(req)) throw new ApiError(403, 'Origine de requête invalide.');
    const user = await apiUser();
    if (!user) return unauthorized();

    const form = await parseForm(req);
    const meta = validate(documentMetaSchema, {
      type: form.get('type'),
      label: form.get('label'),
      documentNumber: form.get('documentNumber') ?? '',
      expiresAt: form.get('expiresAt') ?? '',
    });

    const expiresAt = meta.expiresAt ? new Date(`${meta.expiresAt}T00:00:00`) : null;
    if (meta.expiresAt && (!expiresAt || Number.isNaN(expiresAt.getTime()))) {
      throw new ApiError(400, 'Date de fin de validité invalide.');
    }

    const upload = await readDocUpload(user.id, form);
    const doc = await prisma.document.create({
      data: {
        userId: user.id,
        type: meta.type,
        label: meta.label,
        fileName: upload.fileName,
        storedName: upload.storedName,
        mimeType: upload.mimeType,
        size: upload.size,
        status: 'PENDING',
        documentNumber: meta.documentNumber || null,
        expiresAt,
      },
    });

    await audit({ userId: user.id, action: 'DOCUMENT_UPLOADED', entity: 'Document', entityId: doc.id, ip: getClientIp(req), metadata: { type: meta.type } });
    await notify(user.id, 'SYSTEM', 'Document déposé', `Votre document « ${meta.label} » a été déposé et est en attente de vérification.`, '/account/documents');
    return ok({ document: hideDocNumber(doc) }, 201);
  });
}
