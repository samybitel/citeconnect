import 'server-only';
import { prisma } from './db';
import { stripMetadata } from './images';
import {
  ALLOWED_DOC_MIME,
  MAX_DOCS_PER_USER,
  MAX_DOC_BYTES,
  MAX_DOC_TOTAL_BYTES,
  extForMime,
  isSupportedDoc,
  safeFileName,
  saveDocument,
} from './storage';
import { maskDocumentNumber } from './utils';
import { ApiError } from './api';

/** Le numéro complet d'un document n'a pas à repartir vers le navigateur. */
export function hideDocNumber<T extends { documentNumber: string | null }>(doc: T) {
  return { ...doc, documentNumber: maskDocumentNumber(doc.documentNumber) };
}

/** Contrôles communs aux deux voies d'upload (dépôt et remplacement). */
export async function readDocUpload(userId: string, form: FormData) {
  const file = form.get('file');
  if (!(file instanceof File)) throw new ApiError(400, 'Fichier manquant.');
  if (file.size === 0) throw new ApiError(400, 'Fichier vide.');
  if (!ALLOWED_DOC_MIME.includes(file.type)) {
    throw new ApiError(400, 'Format accepté : PNG, JPEG, WebP ou PDF.');
  }
  if (file.size > MAX_DOC_BYTES) throw new ApiError(400, 'Fichier trop lourd (8 Mo maximum).');

  const buffer = Buffer.from(await file.arrayBuffer());
  // Le Content-Type est déclaré par le client : on vérifie les premiers octets.
  if (!isSupportedDoc(buffer, file.type)) {
    throw new ApiError(400, 'Le contenu du fichier ne correspond pas au format annoncé.');
  }

  const { _count, _sum } = await prisma.document.aggregate({
    where: { userId },
    _count: { _all: true },
    _sum: { size: true },
  });
  if (_count._all >= MAX_DOCS_PER_USER) {
    throw new ApiError(413, `Espace personnel plein (${MAX_DOCS_PER_USER} documents maximum).`);
  }
  if ((_sum.size ?? 0) + buffer.length > MAX_DOC_TOTAL_BYTES) {
    throw new ApiError(413, 'Quota de stockage atteint (60 Mo).');
  }

  const ext = extForMime(file.type);
  if (!ext) throw new ApiError(400, 'Format non pris en charge.');
  // Les images peuvent porter la position GPS de l'appareil photo : on ne les conserve pas.
  const clean = stripMetadata(buffer);
  const storedName = await saveDocument(userId, clean, ext);
  return { storedName, fileName: safeFileName(file.name), mimeType: file.type, size: clean.length };
}
