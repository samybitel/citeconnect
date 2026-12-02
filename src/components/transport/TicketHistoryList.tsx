'use client';

import { StatusBadge } from '@/components/ui/StatusBadge';
import { formatDate } from '@/lib/utils';
import type { Ticket } from '@/components/transport/tickets';

export function TicketHistoryList({ tickets, onView }: { tickets: Ticket[]; onView: (t: Ticket) => void }) {
  return (
    <section>
      <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">Historique d’achats</h2>
      <div className="card divide-y divide-slate-200/70 dark:divide-[#24304a]">
        {tickets.map((t) => (
          <button key={t.id} onClick={() => onView(t)} className="flex w-full items-center gap-3 p-4 text-left transition-colors hover:bg-slate-50 dark:hover:bg-[#172138]">
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-medium text-slate-700 dark:text-slate-200">{t.product.name}</p>
              <p className="truncate text-xs text-muted">Acheté le {formatDate(t.purchasedAt)} · réf. {t.reference}</p>
            </div>
            <StatusBadge kind="ticket" status={t.status} />
          </button>
        ))}
      </div>
    </section>
  );
}
