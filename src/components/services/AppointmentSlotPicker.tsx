'use client';

import { Label } from '@/components/ui/Input';
import { Spinner } from '@/components/ui/Spinner';
import type { Slot } from '@/lib/slots';
import { cn } from '@/lib/utils';

export function AppointmentSlotPicker({ selectedDay, loadingSlots, dayOpen, slots, selectedSlot, onSelectSlot }: {
  selectedDay: Date | null;
  loadingSlots: boolean;
  dayOpen: boolean;
  slots: Slot[] | null;
  selectedSlot: string | null;
  onSelectSlot: (iso: string) => void;
}) {
  // Créneaux
  return (
    <div>
      <Label>Créneaux disponibles</Label>
      {!selectedDay ? (
        <p className="rounded-xl border border-dashed border-slate-300 px-4 py-6 text-center text-sm text-muted dark:border-[#2c3a58]">Sélectionnez une date pour voir les créneaux.</p>
      ) : loadingSlots ? (
        <div className="flex items-center justify-center gap-2 rounded-xl border border-slate-200/70 px-4 py-6 text-sm text-muted dark:border-[#24304a]"><Spinner className="h-4 w-4" /> Chargement des créneaux…</div>
      ) : !dayOpen ? (
        <p className="rounded-xl border border-dashed border-slate-300 px-4 py-6 text-center text-sm text-muted dark:border-[#2c3a58]">Le service est fermé ce jour-là. Choisissez une autre date.</p>
      ) : slots && slots.length > 0 ? (
        <div className="grid grid-cols-3 gap-2 sm:grid-cols-4">
          {slots.map((s) => (
            <button
              key={s.iso}
              type="button"
              disabled={!s.available}
              onClick={() => onSelectSlot(s.iso)}
              className={cn(
                'focus-ring flex h-10 items-center justify-center rounded-xl border text-sm font-medium transition-colors',
                selectedSlot === s.iso
                  ? 'border-brand-600 bg-brand-600 text-white'
                  : s.available
                    ? 'border-slate-300 text-slate-700 hover:border-brand-400 hover:bg-brand-50 dark:border-[#2c3a58] dark:text-slate-200 dark:hover:bg-brand-950'
                    : 'cursor-not-allowed border-slate-200 bg-slate-50 text-slate-300 line-through dark:border-[#24304a] dark:bg-[#0d1526] dark:text-slate-600',
              )}
            >
              {s.label}
            </button>
          ))}
        </div>
      ) : (
        <p className="rounded-xl border border-dashed border-slate-300 px-4 py-6 text-center text-sm text-muted dark:border-[#2c3a58]">Aucun créneau ce jour-là.</p>
      )}
    </div>
  );
}
