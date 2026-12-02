import QRCode from 'qrcode';
import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';

const STORAGE_DIR = path.resolve(process.env.STORAGE_DIR ?? './storage');

export function addDays(base: Date, days: number) {
  const d = new Date(base);
  d.setDate(d.getDate() + days);
  return d;
}

export function atTime(base: Date, h: number, m: number) {
  const d = new Date(base);
  d.setHours(h, m, 0, 0);
  return d;
}

export function nextWeekday(base: Date, daysAhead: number) {
  let d = addDays(base, daysAhead);
  while (d.getDay() === 0 || d.getDay() === 6) d = addDays(d, 1);
  return d;
}

export async function writeDemoDoc(userId: string, name: string, text: string) {
  const dir = path.join(STORAGE_DIR, 'documents', userId);
  await mkdir(dir, { recursive: true });
  const buf = await QRCode.toBuffer(text, { type: 'png', width: 480, margin: 2 });
  const storedName = `${name}.png`;
  await writeFile(path.join(dir, storedName), buf);
  return storedName;
}

export async function writeDemoAvatar(userId: string, initials: string) {
  const dir = path.join(STORAGE_DIR, 'avatars');
  await mkdir(dir, { recursive: true });
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#2553e8"/><stop offset="1" stop-color="#0b2545"/></linearGradient></defs><rect width="256" height="256" fill="url(#g)"/><text x="50%" y="54%" font-family="Arial, sans-serif" font-size="104" font-weight="700" fill="#ffffff" text-anchor="middle" dominant-baseline="middle">${initials}</text></svg>`;
  const rel = path.join('avatars', `${userId}.svg`);
  await writeFile(path.join(STORAGE_DIR, rel), svg);
  return rel;
}
