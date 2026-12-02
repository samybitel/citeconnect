'use client';

import { TicketCard } from '@/components/transport/TicketCard';
import type { Ticket } from '@/components/transport/tickets';

export function TicketsList({ tickets, onView }: { tickets: Ticket[]; onView: (t: Ticket) => void }) {
  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
      {tickets.map((t) => (
        <TicketCard key={t.id} ticket={t} onView={onView} />
      ))}
    </div>
  );
}
