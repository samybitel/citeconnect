'use client';

import { QrCode, Ticket as TicketIcon } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { formatDateTime } from '@/lib/utils';
import { validityLabel, type Ticket } from '@/components/transport/tickets';

export function TicketCard({ ticket, onView }: { ticket: Ticket; onView: (t: Ticket) => void }) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-50 text-brand-600 dark:bg-brand-950 dark:text-brand-300">
              <TicketIcon className="h-5 w-5" />
            </div>
            <div>
              <p className="font-semibold text-slate-800 dark:text-slate-100">{ticket.product.name}</p>
              <p className="text-xs text-muted">Réf. {ticket.reference}</p>
            </div>
          </div>
          <div className="flex flex-col items-end gap-1">
            <StatusBadge kind="ticket" status={ticket.status} />
            {ticket.isDemo && <Badge tone="warning">Démo</Badge>}
          </div>
        </div>
        <dl className="mt-4 space-y-1 text-sm">
          <div className="flex justify-between"><dt className="text-muted">Voyages restants</dt><dd className="font-medium text-slate-700 dark:text-slate-200">{ticket.ridesRemaining >= 99 ? 'Illimité' : ticket.ridesRemaining}</dd></div>
          <div className="flex justify-between"><dt className="text-muted">Validité</dt><dd className="text-slate-700 dark:text-slate-200">{ticket.expiresAt ? formatDateTime(ticket.expiresAt) : `${validityLabel(ticket.product.validityMinutes)} après activation`}</dd></div>
        </dl>
        <Button variant="outline" className="mt-4 w-full" onClick={() => onView(ticket)}><QrCode className="h-4 w-4" /> Voir le ticket</Button>
      </CardContent>
    </Card>
  );
}
