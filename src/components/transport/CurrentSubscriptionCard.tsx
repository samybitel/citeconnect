'use client';

import { Check, RefreshCw } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { daysUntil, formatDate } from '@/lib/utils';
import type { Subscription } from '@/components/transport/subscriptions';

export function CurrentSubscriptionCard({ subscription, onRenew }: { subscription: Subscription; onRenew: () => void }) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wide text-muted">Abonnement actuel</p>
            <p className="mt-1 text-xl font-bold text-navy dark:text-white">{subscription.plan.name}</p>
          </div>
          <div className="flex items-center gap-2">
            <StatusBadge kind="subscription" status={subscription.status} />
            {subscription.isDemo && <Badge tone="warning">Démo</Badge>}
          </div>
        </div>
        <div className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-3">
          <div className="rounded-xl border border-slate-200/70 px-3 py-2 dark:border-[#24304a]">
            <p className="text-xs text-muted">Début</p>
            <p className="text-sm font-medium text-slate-800 dark:text-slate-100">{formatDate(subscription.startDate)}</p>
          </div>
          <div className="rounded-xl border border-slate-200/70 px-3 py-2 dark:border-[#24304a]">
            <p className="text-xs text-muted">Expiration</p>
            <p className="text-sm font-medium text-slate-800 dark:text-slate-100">{formatDate(subscription.endDate)}</p>
          </div>
          <div className="rounded-xl border border-slate-200/70 px-3 py-2 dark:border-[#24304a]">
            <p className="text-xs text-muted">Jours restants</p>
            <p className="text-sm font-medium text-slate-800 dark:text-slate-100">{Math.max(0, daysUntil(subscription.endDate))} j</p>
          </div>
        </div>
        <div className="mt-4 flex flex-wrap items-center gap-3">
          <Button onClick={onRenew}><RefreshCw className="h-4 w-4" /> Renouveler</Button>
          {subscription.autoRenew && <Badge tone="brand"><Check className="h-3 w-3" /> Renouvellement auto</Badge>}
          <span className="text-xs text-muted">Réf. {subscription.reference}</span>
        </div>
      </CardContent>
    </Card>
  );
}
