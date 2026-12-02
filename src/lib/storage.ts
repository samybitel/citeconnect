import 'server-only';
import { mkdir, readFile, writeFile, unlink } from 'node:fs/promises';
import path from 'node:path';
import { randomBytes } from 'node:crypto';

const STORAGE_DIR = path.resolve(process.env.STORAGE_DIR ?? './storage');
const DOCS_DIR = path.join(STORAGE_DIR, 'documents');

function userDir(userId: string) {
  return path.join(DOCS_DIR, userId);
}

/** Empêche toute évasion hors du dossier de stockage privé. */
function safeJoin(userId: string, storedName: string) {
  const base = userDir(userId);
  const target = path.resolve(base, storedName);
  if (!target.startsWith(base + path.sep) && target !== base) {
    throw new Error('Chemin de stockage invalide.');
  }
  return target;
}

export async function saveDocument(userId: string, buffer: Buffer, ext: string) {
  const dir = userDir(userId);
  await mkdir(dir, { recursive: true });
  const storedName = `${randomBytes(16).toString('hex')}${ext}`;
  await writeFile(safeJoin(userId, storedName), buffer);
  return storedName;
}

export async function readDocument(userId: string, storedName: string) {
  return readFile(safeJoin(userId, storedName));
}

export async function deleteDocument(userId: string, storedName: string) {
  try {
    await unlink(safeJoin(userId, storedName));
  } catch {
    // Fichier déjà absent : on ignore.
  }
}

export const ALLOWED_DOC_MIME = ['image/png', 'image/jpeg', 'image/webp', 'application/pdf'];
export const MAX_DOC_BYTES = 8 * 1024 * 1024; // 8 Mo par fichier
export const MAX_DOCS_PER_USER = 25;
export const MAX_DOC_TOTAL_BYTES = 60 * 1024 * 1024; // 60 Mo par compte

/**
 * Type réel du fichier, lu dans ses premiers octets.
 * Le `Content-Type` du navigateur est une déclaration du client : un fichier HTML
 * renommé en .png passerait sans cette vérification, puis s'afficherait comme une page.
 */
export function sniffDoc(buffer: Buffer): string | null {
  if (buffer.length >= 8 && buffer.readUInt32BE(0) === 0x89504e47 && buffer.readUInt32BE(4) === 0x0d0a1a0a) {
    return 'image/png';
  }
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) return 'image/jpeg';
  if (
    buffer.length >= 12 &&
    buffer.toString('ascii', 0, 4) === 'RIFF' &&
    buffer.toString('ascii', 8, 12) === 'WEBP'
  ) {
    return 'image/webp';
  }
  if (buffer.length >= 5 && buffer.toString('ascii', 0, 5) === '%PDF-') return 'application/pdf';
  return null;
}

/** Le type détecté doit correspondre à celui annoncé par le client. */
export function isSupportedDoc(buffer: Buffer, declaredMime: string) {
  return sniffDoc(buffer) === declaredMime;
}

export function extForMime(mime: string) {
  switch (mime) {
    case 'image/png':
      return '.png';
    case 'image/jpeg':
      return '.jpg';
    case 'image/webp':
      return '.webp';
    case 'application/pdf':
      return '.pdf';
    default:
      return null;
  }
}

/**
 * Nom d'affichage assaini : il vient du client et se retrouve dans l'en-tête
 * Content-Disposition, où un guillemet ou un retour à la ligne permettrait d'ajouter
 * des en-têtes à la réponse.
 */
export function safeFileName(name: string, fallback = 'document') {
  const base = (name || fallback).split(/[\\/]/).pop() || fallback;
  const cleaned = base
    .replace(/[\u0000-\u001f"\\]/g, '')
    .replace(/^\.+/, '')
    .trim()
    .slice(0, 120);
  return cleaned || fallback;
}
