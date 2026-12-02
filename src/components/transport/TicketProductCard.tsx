'use client';

import { CreditCard } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { formatCurrency } from '@/lib/utils';
import { validityLabel, type Product } from '@/components/transport/tickets';

export function TicketProductCard({ product, onBuy }: { product: Product; onBuy: (p: Product) => void }) {
  return (
    <Card>
      <CardContent className="flex h-full flex-col p-5">
        <p className="font-semibold text-navy dark:text-white">{product.name}</p>
        <p className="mt-1 text-xs text-muted">{product.description}</p>
        <p className="mt-3 text-2xl font-bold text-navy dark:text-white">{formatCurrency(product.priceCents)}</p>
        <p className="text-xs text-muted">{product.rides >= 99 ? 'Illimité' : `${product.rides} voyage${product.rides > 1 ? 's' : ''}`} · valable {validityLabel(product.validityMinutes)}</p>
        <div className="mt-4 flex-1" />
        <Button className="w-full" onClick={() => onBuy(product)}><CreditCard className="h-4 w-4" /> Acheter</Button>
      </CardContent>
    </Card>
  );
}
