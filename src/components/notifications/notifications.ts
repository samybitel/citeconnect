import {
  Bell,
  CalendarCheck,
  CalendarClock,
  FileCheck2,
  FileX2,
  FolderOpen,
  Info,
  Ticket,
  TriangleAlert,
} from 'lucide-react';
import type { NotificationType } from '@prisma/client';
import { formatDateShort } from '@/lib/utils';

export interface NotificationItem {
  id: string;
  type: NotificationType;
  title: string;
  body: string;
  link: string | null;
  read: boolean;
  isDemo: boolean;
  createdAt: string;
}

export const TYPE_META: Record<NotificationType, { icon: typeof Bell; circle: string }> = {
  APPOINTMENT_CONFIRMED: { icon: CalendarCheck, circle: 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-300' },
  APPOINTMENT_REMINDER: { icon: CalendarClock, circle: 'bg-sky-50 text-sky-600 dark:bg-sky-950/60 dark:text-sky-300' },
  DOCUMENT_VERIFIED: { icon: FileCheck2, circle: 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-300' },
  DOCUMENT_REJECTED: { icon: FileX2, circle: 'bg-red-50 text-red-600 dark:bg-red-950/60 dark:text-red-300' },
  DOSSIER_UPDATED: { icon: FolderOpen, circle: 'bg-brand-50 text-brand-600 dark:bg-brand-950 dark:text-brand-300' },
  SUBSCRIPTION_EXPIRING: { icon: TriangleAlert, circle: 'bg-amber-50 text-amber-600 dark:bg-amber-950/60 dark:text-amber-300' },
  TICKET_PURCHASED: { icon: Ticket, circle: 'bg-brand-50 text-brand-600 dark:bg-brand-950 dark:text-brand-300' },
  SYSTEM: { icon: Info, circle: 'bg-slate-100 text-slate-500 dark:bg-[#172138] dark:text-slate-300' },
};

export function relativeTime(value: string) {
  const d = new Date(value);
  const min = Math.floor((Date.now() - d.getTime()) / 60000);
  if (min < 1) return 'à l’instant';
  if (min < 60) return `il y a ${min} min`;
  const h = Math.floor(min / 60);
  if (h < 24) return `il y a ${h} h`;
  const days = Math.floor(h / 24);
  if (days === 1) return 'hier';
  if (days < 7) return `il y a ${days} j`;
  return formatDateShort(d);
}
