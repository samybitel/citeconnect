'use client';

export function TicketsEmptyState() {
  return (
    <p className="rounded-2xl border border-dashed border-slate-300 px-6 py-10 text-center text-sm text-muted dark:border-[#2c3a58]">
      Aucun ticket valide. Achetez un ticket pour commencer à voyager.
    </p>
  );
}
