'use client';

import { CreditCard, Sparkles } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { formatCurrency } from '@/lib/utils';
import type { Plan } from '@/components/transport/subscriptions';

export function PlanOfferList({ plans, currentPlanId, hasCurrent, onSelect }: {
  plans: Plan[];
  currentPlanId: string | null;
  hasCurrent: boolean;
  onSelect: (plan: Plan) => void;
}) {
  return (
    <section>
      <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">{hasCurrent ? 'Changer de formule' : 'Choisir une formule'}</h2>
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {plans.map((p) => (
          <Card key={p.id} className={p.popular ? 'ring-2 ring-brand-500' : ''}>
            <CardContent className="flex h-full flex-col p-5">
              <div className="flex items-center justify-between">
                <p className="font-semibold text-navy dark:text-white">{p.name}</p>
                {p.popular && <Badge tone="brand"><Sparkles className="h-3 w-3" /> Populaire</Badge>}
              </div>
              <p className="mt-1 text-xs text-muted">{p.description}</p>
              <p className="mt-3 text-2xl font-bold text-navy dark:text-white">{formatCurrency(p.priceCents)}</p>
              <p className="text-xs text-muted">{p.durationDays} jours · Bus · Train · Tram</p>
              <div className="mt-4 flex-1" />
              <Button variant={currentPlanId === p.id ? 'outline' : 'primary'} className="w-full" onClick={() => onSelect(p)}>
                <CreditCard className="h-4 w-4" /> {currentPlanId === p.id ? 'Renouveler' : 'Souscrire'}
              </Button>
            </CardContent>
          </Card>
        ))}
      </div>
    </section>
  );
}
