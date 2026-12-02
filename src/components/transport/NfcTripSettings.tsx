'use client';

import { Nfc } from 'lucide-react';
import { Icon } from '@/components/icons';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { FieldHint, Input, Label } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { TRANSPORT_MODES, modeMeta } from '@/lib/constants';
import { cn } from '@/lib/utils';
import type { NfcMode, NfcSub, NfcTicket, Phase } from '@/components/transport/nfc';

export function NfcTripSettings({
  mode,
  line,
  stop,
  ticketId,
  tickets,
  activeSub,
  phase,
  onModeChange,
  onLineChange,
  onStopChange,
  onTicketChange,
  onValidate,
}: {
  mode: NfcMode;
  line: string;
  stop: string;
  ticketId: string;
  tickets: NfcTicket[];
  activeSub: NfcSub | null;
  phase: Phase;
  onModeChange: (m: NfcMode) => void;
  onLineChange: (v: string) => void;
  onStopChange: (v: string) => void;
  onTicketChange: (v: string) => void;
  onValidate: () => void;
}) {
  const meta = modeMeta(mode);

  return (
    <Card>
      <CardHeader>
        <CardTitle>Paramètres du voyage</CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        <div>
          <Label>Mode de transport</Label>
          <div className="grid grid-cols-3 gap-2">
            {TRANSPORT_MODES.map((m) => (
              <button
                key={m.id}
                type="button"
                onClick={() => onModeChange(m.id)}
                className={cn(
                  'focus-ring flex flex-col items-center gap-1.5 rounded-xl border px-3 py-3 text-sm font-medium transition-colors',
                  mode === m.id ? 'border-brand-600 bg-brand-50 text-brand-700 dark:bg-brand-950 dark:text-brand-200' : 'border-slate-300 text-slate-600 hover:bg-slate-50 dark:border-[#2c3a58] dark:text-slate-300 dark:hover:bg-[#172138]',
                )}
              >
                <Icon name={m.icon} className="h-5 w-5" /> {m.label}
              </button>
            ))}
          </div>
        </div>

        <div>
          <Label htmlFor="nfc-line">Ligne</Label>
          <Select id="nfc-line" value={line} onChange={(e) => onLineChange(e.target.value)}>
            {meta.lines.map((l) => (
              <option key={l.name} value={l.name}>{l.name} — {l.label}</option>
            ))}
          </Select>
        </div>

        <div>
          <Label htmlFor="nfc-stop">Arrêt</Label>
          <Input id="nfc-stop" value={stop} onChange={(e) => onStopChange(e.target.value)} placeholder="Ex. Gare centrale" maxLength={80} />
        </div>

        <div>
          <Label htmlFor="nfc-ticket">Titre de transport</Label>
          <Select id="nfc-ticket" value={ticketId} onChange={(e) => onTicketChange(e.target.value)}>
            <option value="">Automatique (abonnement si actif)</option>
            {tickets.map((t) => (
              <option key={t.id} value={t.id}>{t.product.name} · {t.ridesRemaining >= 99 ? 'illimité' : `${t.ridesRemaining} voyage(s)`}</option>
            ))}
          </Select>
          <FieldHint>
            {activeSub ? 'Votre abonnement actif sera utilisé en priorité.' : tickets.length > 0 ? 'Choisissez un ticket à consommer.' : 'Aucun ticket valide : la validation échouera sans abonnement.'}
          </FieldHint>
        </div>

        <Button className="w-full" onClick={onValidate} loading={phase === 'reading'}><Nfc className="h-4 w-4" /> Valider le voyage</Button>
      </CardContent>
    </Card>
  );
}
