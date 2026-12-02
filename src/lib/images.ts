import 'server-only';

/**
 * Retrait des métadonnées des images déposées (photo de profil).
 * Un JPEG sorti d'un téléphone contient l'appareil, la date de prise de vue et souvent
 * les coordonnées GPS : le publier sur un avatar les rendrait publiques.
 * Les fichiers sont réécrits segment par segment, sans ré-encodage (aucune dépendance
 * native, donc rien de cassé sur l'hébergement), en ne gardant que ce qui sert à l'affichage.
 */

const PNG_KEEP_OTHER = new Set(['tEXt', 'zTXt', 'iTXt', 'eXIf', 'tIME', 'sPLT']);
const JPEG_APP0_JFIF = Buffer.from('JFIF');
const WEBP_DROP = new Set(['EXIF', 'XMP ']);

function isPng(buf: Buffer) {
  return buf.length > 12 && buf.readUInt32BE(0) === 0x89504e47 && buf.readUInt32BE(4) === 0x0d0a1a0a;
}

function stripPng(buf: Buffer) {
  const out: Buffer[] = [buf.subarray(0, 8)];
  let pos = 8;
  let complete = false;
  while (pos + 8 <= buf.length) {
    const size = buf.readUInt32BE(pos);
    const type = buf.toString('ascii', pos + 4, pos + 8);
    const end = pos + 12 + size;
    if (end > buf.length) break;
    // Les chunks dont la première lettre est majuscule sont critiques au décodage.
    const keep = (type[0] >= 'A' && type[0] <= 'Z') || !PNG_KEEP_OTHER.has(type);
    if (keep) out.push(buf.subarray(pos, end));
    pos = end;
    if (type === 'IEND') {
      complete = true;
      break;
    }
  }
  // Fichier incomplet ou inhabituel : mieux vaut renvoyer l'original qu'une image tronquée.
  return complete ? Buffer.concat(out) : buf;
}

function stripJpeg(buf: Buffer) {
  if (buf.length < 4 || buf[0] !== 0xff || buf[1] !== 0xd8) return buf;
  const out: Buffer[] = [buf.subarray(0, 2)];
  let pos = 2;
  while (pos + 4 <= buf.length) {
    if (buf[pos] !== 0xff) break;
    const marker = buf[pos + 1];
    if (marker === 0xd9 || marker === 0xda) {
      // EOI ou début des données image : la suite n'est plus structurée, on la garde telle quelle.
      out.push(buf.subarray(pos));
      return Buffer.concat(out);
    }
    if (marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      out.push(buf.subarray(pos, pos + 2));
      pos += 2;
      continue;
    }
    const size = buf.readUInt16BE(pos + 2);
    if (size < 2 || pos + 2 + size > buf.length) break;
    const segment = buf.subarray(pos, pos + 2 + size);
    const isAppn = marker >= 0xe0 && marker <= 0xef;
    const isComment = marker === 0xfe;
    const keepsJfif = marker === 0xe0 && segment.includes(JPEG_APP0_JFIF);
    if (!isAppn && !isComment) out.push(segment);
    else if (keepsJfif) out.push(segment);
    pos += 2 + size;
  }
  // Aucune marque de fin trouvée : structure inattendue, on ne touche à rien.
  return buf;
}

function stripWebp(buf: Buffer) {
  if (buf.length < 16) return buf;
  if (buf.toString('ascii', 0, 4) !== 'RIFF' || buf.toString('ascii', 8, 12) !== 'WEBP') return buf;
  const chunks: Buffer[] = [];
  let pos = 12;
  while (pos + 8 <= buf.length) {
    const fourCC = buf.toString('ascii', pos, pos + 4);
    const size = buf.readUInt32LE(pos + 4);
    const padded = size + (size % 2);
    const end = pos + 8 + padded;
    if (end > buf.length) break;
    if (!WEBP_DROP.has(fourCC)) chunks.push(buf.subarray(pos, end));
    pos = end;
  }
  if (pos !== buf.length) return buf;
  const body = Buffer.concat(chunks);
  const header = Buffer.alloc(12);
  header.write('RIFF', 0, 'ascii');
  header.writeUInt32LE(4 + body.length, 4);
  header.write('WEBP', 8, 'ascii');
  return Buffer.concat([header, body]);
}

/** Supprime EXIF/XMP/commentaires textuels ; renvoie l'original si le format n'est pas connu. */
export function stripMetadata(buf: Buffer) {
  try {
    if (isPng(buf)) return stripPng(buf);
    if (buf[0] === 0xff && buf[1] === 0xd8) return stripJpeg(buf);
    if (buf.toString('ascii', 0, 4) === 'RIFF') return stripWebp(buf);
  } catch {
    // Image malformée : mieux vaut la servir telle quelle que de la corrompre ici.
    return buf;
  }
  return buf;
}
