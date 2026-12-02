'use client';

import { StatusBadge } from '@/components/ui/StatusBadge';
import { formatDate } from '@/lib/utils';
import type { Subscription } from '@/components/transport/subscriptions';

export function SubscriptionHistoryList({ subscriptions }: { subscriptions: Subscription[] }) {
  return (
    <section>
      <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">Historique</h2>
      <div className="card divide-y divide-slate-200/70 dark:divide-[#24304a]">
        {subscriptions.map((s) => (
          <div key={s.id} className="flex items-center gap-3 p-4">
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-medium text-slate-700 dark:text-slate-200">{s.plan.name}</p>
              <p className="truncate text-xs text-muted">{formatDate(s.startDate)} → {formatDate(s.endDate)} · réf. {s.reference}</p>
            </div>
            <StatusBadge kind="subscription" status={s.status} />
          </div>
        ))}
      </div>
    </section>
  );
}
