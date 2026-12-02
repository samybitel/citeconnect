'use client';

import { useCallback, useEffect, useState } from 'react';
import { useToast } from '@/components/ui/Toast';
import { api, errorMessage } from '@/lib/client';
import { modeMeta } from '@/lib/constants';
import { NfcReaderZone } from '@/components/transport/NfcReaderZone';
import { NfcTripSettings } from '@/components/transport/NfcTripSettings';
import { NfcValidationHistory } from '@/components/transport/NfcValidationHistory';
import type { NfcMode, NfcResult, NfcSub, NfcTicket, Phase, Validation } from '@/components/transport/nfc';

export function NfcSimulator() {
  const toast = useToast();
  const [mode, setMode] = useState<NfcMode>('BUS');
  const [line, setLine] = useState(modeMeta('BUS').lines[0].name);
  const [stop, setStop] = useState('Gare centrale');
  const [ticketId, setTicketId] = useState('');
  const [tickets, setTickets] = useState<NfcTicket[]>([]);
  const [activeSub, setActiveSub] = useState<NfcSub | null>(null);
  const [history, setHistory] = useState<Validation[]>([]);
  const [phase, setPhase] = useState<Phase>('idle');
  const [result, setResult] = useState<NfcResult | null>(null);

  const loadData = useCallback(async () => {
    try {
      const [t, s, h] = await Promise.all([
        api<{ tickets: NfcTicket[] }>('/api/tickets'),
        api<{ subscriptions: NfcSub[] }>('/api/subscriptions'),
        api<{ validations: Validation[] }>('/api/nfc'),
      ]);
      setTickets(t.tickets.filter((x) => x.status === 'VALID'));
      const now = Date.now();
      setActiveSub(s.subscriptions.find((x) => x.status === 'ACTIVE' && new Date(x.endDate).getTime() >= now) ?? null);
      setHistory(h.validations);
    } catch (e) {
      toast.error('Erreur de chargement', errorMessage(e));
    }
  }, [toast]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  function changeMode(m: NfcMode) {
    setMode(m);
    setLine(modeMeta(m).lines[0].name);
    setPhase('idle');
    setResult(null);
  }

  async function validate() {
    if (phase === 'reading') return;
    if (!stop.trim()) {
      toast.error('Arrêt requis', 'Indiquez l’arrêt de validation.');
      return;
    }
    setPhase('reading');
    setResult(null);
    await new Promise((r) => setTimeout(r, 1200));
    try {
      const data = await api<{ validation: Validation }>('/api/nfc', {
        method: 'POST',
        body: JSON.stringify({ mode, ticketId: ticketId || undefined, line, stop: stop.trim() }),
      });
      setResult({ status: data.validation.status, message: data.validation.message });
      setPhase(data.validation.status === 'SUCCESS' ? 'success' : 'failed');
      await loadData();
    } catch (e) {
      setResult({ status: 'FAILED', message: errorMessage(e) });
      setPhase('failed');
    }
  }

  return (
    <div className="space-y-6">
      <div className="rounded-2xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-800 dark:border-amber-900 dark:bg-amber-950/40 dark:text-amber-200">
        <strong>Simulation NFC Express.</strong> Aucune transaction réelle n’est effectuée : cette interface reproduit le comportement d’une validation sans contact à des fins de démonstration.
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* Zone de validation */}
        <NfcReaderZone phase={phase} result={result} activeSub={activeSub} onValidate={validate} />

        {/* Paramètres */}
        <NfcTripSettings
          mode={mode}
          line={line}
          stop={stop}
          ticketId={ticketId}
          tickets={tickets}
          activeSub={activeSub}
          phase={phase}
          onModeChange={changeMode}
          onLineChange={setLine}
          onStopChange={setStop}
          onTicketChange={setTicketId}
          onValidate={validate}
        />
      </div>

      {/* Historique */}
      <NfcValidationHistory history={history} />
    </div>
  );
}
