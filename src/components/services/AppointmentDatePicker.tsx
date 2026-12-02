'use client';

import { useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { Label } from '@/components/ui/Input';
import { isOpenDay } from '@/lib/slots';
import { cn } from '@/lib/utils';
import { startOfToday, WEEKDAYS, ymd } from './appointmentBookingUtils';

export function AppointmentDatePicker({ service, selectedDay, initialDate, onPickDay }: { service: string; selectedDay: Date | null; initialDate: Date | null; onPickDay: (d: Date) => void }) {
  const [cursor, setCursor] = useState(() => {
    const base = initialDate ?? new Date();
    return { year: base.getFullYear(), month: base.getMonth() };
  });

  const today = startOfToday();
  const monthLabel = useMemo(
    () => new Intl.DateTimeFormat('fr-FR', { month: 'long', year: 'numeric' }).format(new Date(cursor.year, cursor.month, 1)),
    [cursor],
  );
  const canGoPrev = cursor.year > today.getFullYear() || (cursor.year === today.getFullYear() && cursor.month > today.getMonth());

  function shiftMonth(delta: number) {
    setCursor((c) => {
      const d = new Date(c.year, c.month + delta, 1);
      return { year: d.getFullYear(), month: d.getMonth() };
    });
  }

  const firstWeekday = (new Date(cursor.year, cursor.month, 1).getDay() + 6) % 7;
  const daysInMonth = new Date(cursor.year, cursor.month + 1, 0).getDate();
  const cells: (Date | null)[] = [
    ...Array.from({ length: firstWeekday }, () => null),
    ...Array.from({ length: daysInMonth }, (_, i) => new Date(cursor.year, cursor.month, i + 1)),
  ];

  // Calendrier
  return (
    <div>
      <Label>Choisissez une date</Label>
      <div className="rounded-2xl border border-slate-200/70 p-4 dark:border-[#24304a]">
        <div className="mb-3 flex items-center justify-between">
          <button type="button" onClick={() => shiftMonth(-1)} disabled={!canGoPrev} className="focus-ring rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 disabled:opacity-30 dark:hover:bg-[#172138]" aria-label="Mois précédent">
            <ChevronLeft className="h-5 w-5" />
          </button>
          <p className="text-sm font-semibold capitalize text-slate-800 dark:text-slate-100">{monthLabel}</p>
          <button type="button" onClick={() => shiftMonth(1)} className="focus-ring rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 dark:hover:bg-[#172138]" aria-label="Mois suivant">
            <ChevronRight className="h-5 w-5" />
          </button>
        </div>
        <div className="grid grid-cols-7 gap-1 text-center">
          {WEEKDAYS.map((w) => (
            <div key={w} className="pb-1 text-[11px] font-medium uppercase text-muted">{w}</div>
          ))}
          {cells.map((d, i) => {
            if (!d) return <div key={`b${i}`} />;
            const past = d < today;
            const open = isOpenDay(service as never, d);
            const selectable = open && !past;
            const isSelected = selectedDay && ymd(d) === ymd(selectedDay);
            return (
              <button
                key={ymd(d)}
                type="button"
                disabled={!selectable}
                onClick={() => onPickDay(d)}
                className={cn(
                  'focus-ring flex h-9 items-center justify-center rounded-lg text-sm transition-colors',
                  isSelected
                    ? 'bg-brand-600 font-semibold text-white'
                    : selectable
                      ? 'text-slate-700 hover:bg-brand-50 dark:text-slate-200 dark:hover:bg-brand-950'
                      : 'cursor-not-allowed text-slate-300 dark:text-slate-600',
                )}
              >
                {d.getDate()}
              </button>
            );
          })}
        </div>
        <p className="mt-3 text-xs text-muted">Les jours grisés sont fermés ou déjà passés.</p>
      </div>
    </div>
  );
}
