'use client';

import { useCallback, useEffect, useState } from 'react';
import { PageLoader } from '@/components/ui/Spinner';
import { useToast } from '@/components/ui/Toast';
import { api, errorMessage } from '@/lib/client';
import { BuyTicketModal } from '@/components/transport/BuyTicketModal';
import { TicketHistoryList } from '@/components/transport/TicketHistoryList';
import { TicketPurchaseList } from '@/components/transport/TicketPurchaseList';
import { TicketQrModal } from '@/components/transport/TicketQrModal';
import { TicketsEmptyState } from '@/components/transport/TicketsEmptyState';
import { TicketsList } from '@/components/transport/TicketsList';
import type { Product, Ticket } from '@/components/transport/tickets';

export type { Product } from '@/components/transport/tickets';

export function TicketsManager({ products }: { products: Product[] }) {
  const toast = useToast();
  const [tickets, setTickets] = useState<Ticket[] | null>(null);
  const [buyTarget, setBuyTarget] = useState<Product | null>(null);
  const [quantity, setQuantity] = useState(1);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [viewTicket, setViewTicket] = useState<Ticket | null>(null);

  const load = useCallback(async () => {
    try {
      const data = await api<{ tickets: Ticket[] }>('/api/tickets');
      setTickets(data.tickets);
    } catch (e) {
      toast.error('Erreur de chargement', errorMessage(e));
      setTickets([]);
    }
  }, [toast]);

  useEffect(() => {
    load();
  }, [load]);

  function openBuy(p: Product) {
    setBuyTarget(p);
    setQuantity(1);
    setError(null);
  }

  async function confirmBuy() {
    if (!buyTarget) return;
    setSaving(true);
    setError(null);
    try {
      await api('/api/tickets', { method: 'POST', body: JSON.stringify({ productId: buyTarget.id, quantity }) });
      toast.success('Achat confirmé', `${quantity} × ${buyTarget.name} — paiement simulé.`);
      setBuyTarget(null);
      await load();
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setSaving(false);
    }
  }

  if (tickets === null) return <PageLoader />;

  const active = tickets.filter((t) => t.status === 'VALID');
  const history = tickets.filter((t) => t.status !== 'VALID');

  return (
    <div className="space-y-8">
      <TicketPurchaseList products={products} onBuy={openBuy} />

      <section>
        <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">Mes tickets ({active.length})</h2>
        {active.length === 0 ? <TicketsEmptyState /> : <TicketsList tickets={active} onView={setViewTicket} />}
      </section>

      {history.length > 0 && <TicketHistoryList tickets={history} onView={setViewTicket} />}

      {/* Achat */}
      <BuyTicketModal
        product={buyTarget}
        quantity={quantity}
        onQuantityChange={setQuantity}
        saving={saving}
        error={error}
        onClose={() => setBuyTarget(null)}
        onConfirm={confirmBuy}
      />

      {/* Ticket numérique */}
      <TicketQrModal ticket={viewTicket} onClose={() => setViewTicket(null)} />
    </div>
  );
}
