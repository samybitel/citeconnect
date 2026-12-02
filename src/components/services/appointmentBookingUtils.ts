import { SERVICE_CATEGORIES } from '@/lib/constants';

export const WEEKDAYS = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
export const SERVICE_OPTIONS = [...SERVICE_CATEGORIES.map((c) => c.id), 'ACCOUNT'] as string[];

export function pad(n: number) {
  return n.toString().padStart(2, '0');
}
export function ymd(d: Date) {
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}
export function startOfToday() {
  const n = new Date();
  return new Date(n.getFullYear(), n.getMonth(), n.getDate());
}
