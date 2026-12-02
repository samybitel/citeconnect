'use client';

import { CreditCard } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Label } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { formatCurrency } from '@/lib/utils';
import type { Product } from '@/components/transport/tickets';

export function BuyTicketModal({ product, quantity, onQuantityChange, saving, error, onClose, onConfirm }: {
  product: Product | null;
  quantity: number;
  onQuantityChange: (n: number) => void;
  saving: boolean;
  error: string | null;
  onClose: () => void;
  onConfirm: () => void;
}) {
  return (
    <Modal open={!!product} onClose={onClose} title="Acheter un ticket" footer={
      <>
        <Button variant="ghost" onClick={onClose}>Annuler</Button>
        <Button loading={saving} onClick={onConfirm}><CreditCard className="h-4 w-4" /> Payer {product ? formatCurrency(product.priceCents * quantity) : ''}</Button>
      </>
    }>
      {product && (
        <div className="space-y-4">
          {error && <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300">{error}</div>}
          <div className="rounded-xl border border-slate-200/70 bg-slate-50 p-4 dark:border-[#24304a] dark:bg-[#0d1526]">
            <p className="font-semibold text-slate-800 dark:text-slate-100">{product.name}</p>
            <p className="mt-1 text-xs text-muted">{product.description}</p>
          </div>
          <div>
            <Label htmlFor="qty">Quantité</Label>
            <Select id="qty" value={quantity} onChange={(e) => onQuantityChange(Number(e.target.value))}>
              {Array.from({ length: 10 }, (_, i) => i + 1).map((n) => (
                <option key={n} value={n}>{n}</option>
              ))}
            </Select>
          </div>
          <div className="flex items-center justify-between rounded-xl bg-brand-50 px-4 py-3 dark:bg-brand-950/40">
            <span className="text-sm text-slate-700 dark:text-slate-200">Total</span>
            <span className="text-lg font-bold text-navy dark:text-white">{formatCurrency(product.priceCents * quantity)}</span>
          </div>
          <p className="text-xs text-muted">Démonstration : aucun paiement réel n’est effectué.</p>
        </div>
      )}
    </Modal>
  );
}
