'use client';

import { useCallback, useEffect, useState } from 'react';
import { PageLoader } from '@/components/ui/Spinner';
import { useToast } from '@/components/ui/Toast';
import { api, errorMessage } from '@/lib/client';
import { CurrentSubscriptionCard } from '@/components/transport/CurrentSubscriptionCard';
import { PlanOfferList } from '@/components/transport/PlanOfferList';
import { SubscribeModal } from '@/components/transport/SubscribeModal';
import { SubscriptionHistoryList } from '@/components/transport/SubscriptionHistoryList';
import type { Plan, Subscription } from '@/components/transport/subscriptions';

export type { Plan } from '@/components/transport/subscriptions';

export function SubscriptionsManager({ plans }: { plans: Plan[] }) {
  const toast = useToast();
  const [subs, setSubs] = useState<Subscription[] | null>(null);
  const [target, setTarget] = useState<Plan | null>(null);
  const [autoRenew, setAutoRenew] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    try {
      const data = await api<{ subscriptions: Subscription[] }>('/api/subscriptions');
      setSubs(data.subscriptions);
    } catch (e) {
      toast.error('Erreur de chargement', errorMessage(e));
      setSubs([]);
    }
  }, [toast]);

  useEffect(() => {
    load();
  }, [load]);

  const now = Date.now();
  const current = subs?.find((s) => s.status === 'ACTIVE' && new Date(s.endDate).getTime() >= now) ?? null;
  const history = subs?.filter((s) => s !== current) ?? [];

  function openPlan(plan: Plan) {
    setTarget(plan);
    setAutoRenew(current?.planId === plan.id ? current.autoRenew : false);
    setError(null);
  }

  async function confirm() {
    if (!target) return;
    setSaving(true);
    setError(null);
    try {
      await api('/api/subscriptions', { method: 'POST', body: JSON.stringify({ planId: target.id, autoRenew }) });
      toast.success('Abonnement activé', `${target.name} — paiement simulé confirmé.`);
      setTarget(null);
      await load();
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setSaving(false);
    }
  }

  if (subs === null) return <PageLoader />;

  return (
    <div className="space-y-8">
      {current && <CurrentSubscriptionCard subscription={current} onRenew={() => openPlan(current.plan)} />}

      <PlanOfferList
        plans={plans}
        currentPlanId={current?.planId ?? null}
        hasCurrent={!!current}
        onSelect={openPlan}
      />

      {history.length > 0 && <SubscriptionHistoryList subscriptions={history} />}

      <SubscribeModal
        plan={target}
        autoRenew={autoRenew}
        onAutoRenewChange={setAutoRenew}
        saving={saving}
        error={error}
        onClose={() => setTarget(null)}
        onConfirm={confirm}
      />
    </div>
  );
}
