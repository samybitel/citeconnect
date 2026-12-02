'use client';

import { Check, Nfc, X } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent } from '@/components/ui/Card';
import { Spinner } from '@/components/ui/Spinner';
import { cn } from '@/lib/utils';
import { NfcValidationResult } from '@/components/transport/NfcValidationResult';
import type { NfcResult, NfcSub, Phase } from '@/components/transport/nfc';

export function NfcReaderZone({ phase, result, activeSub, onValidate }: { phase: Phase; result: NfcResult | null; activeSub: NfcSub | null; onValidate: () => void }) {
  return (
    <Card>
      <CardContent className="flex flex-col items-center gap-5 p-6">
        <button
          type="button"
          onClick={onValidate}
          disabled={phase === 'reading'}
          className="focus-ring relative flex h-52 w-52 items-center justify-center rounded-full transition-transform active:scale-95 disabled:cursor-wait"
          aria-label="Simuler une validation sans contact"
        >
          <span className={cn(
            'absolute inset-0 rounded-full transition-colors',
            phase === 'success' ? 'bg-emerald-500' : phase === 'failed' ? 'bg-red-500' : 'bg-gradient-to-br from-brand-500 to-navy',
          )} />
          {phase === 'reading' && <span className="absolute inset-0 animate-ping rounded-full bg-brand-400/40" />}
          <span className="relative flex flex-col items-center gap-2 text-white">
            {phase === 'reading' ? <Spinner className="h-12 w-12 text-white" /> : phase === 'success' ? <Check className="h-14 w-14" /> : phase === 'failed' ? <X className="h-14 w-14" /> : <Nfc className="h-14 w-14" />}
            <span className="text-sm font-medium">
              {phase === 'reading' ? 'Lecture…' : phase === 'success' ? 'Validé' : phase === 'failed' ? 'Refusé' : 'Approcher'}
            </span>
          </span>
        </button>

        <NfcValidationResult phase={phase} result={result} />

        {activeSub && (
          <Badge tone="success"><Check className="h-3 w-3" /> Abonnement {activeSub.plan.name} actif</Badge>
        )}
      </CardContent>
    </Card>
  );
}
