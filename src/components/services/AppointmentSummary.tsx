'use client';

import { CalendarDays, Check, Clock, MapPin } from 'lucide-react';
import { APPOINTMENT_LOCATIONS, SERVICE_LABELS } from '@/lib/constants';
import { formatDate, formatTime } from '@/lib/utils';

export function AppointmentSummary({ slotIso, service, durationMin }: { slotIso: string | null; service: string; durationMin: number }) {
  // Récapitulatif
  if (!slotIso) return null;
  return (
    <div className="rounded-2xl border border-brand-200 bg-brand-50/60 p-4 dark:border-brand-900 dark:bg-brand-950/30">
      <p className="mb-2 flex items-center gap-2 text-sm font-semibold text-brand-800 dark:text-brand-200"><Check className="h-4 w-4" /> Récapitulatif</p>
      <dl className="space-y-1.5 text-sm">
        <div className="flex items-center gap-2 text-slate-700 dark:text-slate-200"><CalendarDays className="h-4 w-4 text-brand-500" /> {formatDate(slotIso)} à {formatTime(slotIso)}</div>
        <div className="flex items-center gap-2 text-slate-700 dark:text-slate-200"><Clock className="h-4 w-4 text-brand-500" /> {SERVICE_LABELS[service as keyof typeof SERVICE_LABELS]} · {durationMin} min</div>
        <div className="flex items-center gap-2 text-slate-700 dark:text-slate-200"><MapPin className="h-4 w-4 text-brand-500" /> {APPOINTMENT_LOCATIONS[service as keyof typeof APPOINTMENT_LOCATIONS]}</div>
      </dl>
    </div>
  );
}
