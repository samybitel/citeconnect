'use client';

import { CreditCard } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { formatCurrency } from '@/lib/utils';
import type { Plan } from '@/components/transport/subscriptions';

export function SubscribeModal({ plan, autoRenew, onAutoRenewChange, saving, error, onClose, onConfirm }: {
  plan: Plan | null;
  autoRenew: boolean;
  onAutoRenewChange: (v: boolean) => void;
  saving: boolean;
  error: string | null;
  onClose: () => void;
  onConfirm: () => void;
}) {
  return (
    <Modal open={!!plan} onClose={onClose} title="Confirmer la souscription" footer={
      <>
        <Button variant="ghost" onClick={onClose}>Annuler</Button>
        <Button loading={saving} onClick={onConfirm}><CreditCard className="h-4 w-4" /> Payer {plan ? formatCurrency(plan.priceCents) : ''}</Button>
      </>
    }>
      {plan && (
        <div className="space-y-4">
          {error && <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300">{error}</div>}
          <div className="rounded-xl border border-slate-200/70 bg-slate-50 p-4 dark:border-[#24304a] dark:bg-[#0d1526]">
            <div className="flex items-center justify-between">
              <p className="font-semibold text-slate-800 dark:text-slate-100">{plan.name}</p>
              <p className="text-lg font-bold text-navy dark:text-white">{formatCurrency(plan.priceCents)}</p>
            </div>
            <p className="mt-1 text-xs text-muted">{plan.description} · {plan.durationDays} jours</p>
          </div>
          <label className="flex cursor-pointer items-center gap-3 rounded-xl border border-slate-200/70 px-4 py-3 dark:border-[#24304a]">
            <input type="checkbox" checked={autoRenew} onChange={(e) => onAutoRenewChange(e.target.checked)} className="h-4 w-4 accent-brand-600" />
            <span className="text-sm text-slate-700 dark:text-slate-200">Activer le renouvellement automatique</span>
          </label>
          <p className="text-xs text-muted">
            Démonstration : aucun paiement réel n’est effectué. Un point d’intégration permettra de connecter le prestataire de paiement de la ville.
          </p>
        </div>
      )}
    </Modal>
  );
}
