'use client';

import { TicketProductCard } from '@/components/transport/TicketProductCard';
import type { Product } from '@/components/transport/tickets';

export function TicketPurchaseList({ products, onBuy }: { products: Product[]; onBuy: (p: Product) => void }) {
  return (
    <section>
      <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">Acheter un ticket</h2>
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
        {products.map((p) => (
          <TicketProductCard key={p.id} product={p} onBuy={onBuy} />
        ))}
      </div>
    </section>
  );
}
