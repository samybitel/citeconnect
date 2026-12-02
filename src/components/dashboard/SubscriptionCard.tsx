import type { Subscription, TransportPlan } from '@prisma/client';
import Link from 'next/link';
import { ArrowRight, Ticket } from 'lucide-react';
import { daysUntil, formatDate } from '@/lib/utils';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { EmptyState } from '@/components/ui/EmptyState';
import { StatusBadge } from '@/components/ui/StatusBadge';

export function SubscriptionCard({ subscription }: { subscription: (Subscription & { plan: TransportPlan }) | null }) {
  const subDays = subscription ? daysUntil(subscription.endDate) : null;

  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between">
        <CardTitle className="flex items-center gap-2"><Ticket className="h-4 w-4 text-brand-500" /> Abonnement transport</CardTitle>
        <Link href="/transport/subscriptions" className="text-sm font-medium text-brand-600 hover:underline dark:text-brand-400">Gérer</Link>
      </CardHeader>
      <CardContent>
        {subscription ? (
          <div className="rounded-2xl border border-slate-200/70 p-4 dark:border-[#24304a]">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-lg font-semibold text-navy dark:text-white">{subscription.plan.name}</p>
                <p className="text-xs text-muted">Bus · Train · Tramway</p>
              </div>
              <StatusBadge kind="subscription" status={subscription.status} />
            </div>
            <div className="mt-4 flex items-end justify-between">
              <div>
                <p className="text-xs text-muted">Expire le</p>
                <p className="text-sm font-medium text-slate-800 dark:text-slate-100">{formatDate(subscription.endDate)}</p>
              </div>
              {subDays !== null && (
                <Badge tone={subDays <= 7 ? 'warning' : 'brand'}>{subDays > 0 ? `${subDays} j restants` : 'Expiré'}</Badge>
              )}
            </div>
            <Link href="/transport/subscriptions" className="mt-4 inline-flex items-center gap-1.5 text-sm font-medium text-brand-600 hover:underline dark:text-brand-400">
              Renouveler l’abonnement <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        ) : (
          <EmptyState icon={<Ticket className="h-5 w-5" />} title="Aucun abonnement actif" description="Souscrivez à un abonnement pour voyager sur tout le réseau." action={<Link href="/transport/subscriptions" className="text-sm font-medium text-brand-600 hover:underline">Voir les abonnements</Link>} className="py-8" />
        )}
      </CardContent>
    </Card>
  );
}
