'use client';

import { Badge } from '@/components/ui/Badge';
import { Modal } from '@/components/ui/Modal';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { formatDateTime } from '@/lib/utils';
import { groupCode, type Ticket } from '@/components/transport/tickets';

export function TicketQrModal({ ticket, onClose }: { ticket: Ticket | null; onClose: () => void }) {
  return (
    <Modal open={!!ticket} onClose={onClose} title="Ticket numérique" size="sm">
      {ticket && (
        <div className="flex flex-col items-center gap-4 text-center">
          <div className="flex items-center gap-2">
            <StatusBadge kind="ticket" status={ticket.status} />
            {ticket.isDemo && <Badge tone="warning">Fictif</Badge>}
          </div>
          <div className="rounded-2xl border border-slate-200 bg-white p-3 dark:border-[#24304a]">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={ticket.qrDataUrl} alt={`QR code du ticket ${ticket.reference}`} width={220} height={220} className="h-[220px] w-[220px]" />
          </div>
          <p className="font-mono text-sm tracking-widest text-slate-700 dark:text-slate-200">{groupCode(ticket.code)}</p>
          <div className="w-full space-y-1 text-sm">
            <p className="font-semibold text-slate-800 dark:text-slate-100">{ticket.product.name}</p>
            <p className="text-xs text-muted">
              {ticket.ridesRemaining >= 99 ? 'Voyages illimités' : `${ticket.ridesRemaining} voyage(s) restant(s)`}
              {ticket.expiresAt ? ` · expire le ${formatDateTime(ticket.expiresAt)}` : ''}
            </p>
          </div>
          <p className="text-xs text-muted">Présentez ce QR code au validateur. NFC Express est une simulation : aucune transaction réelle n’est effectuée.</p>
        </div>
      )}
    </Modal>
  );
}
