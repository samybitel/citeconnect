'use client';

import { cn } from '@/lib/utils';
import type { NfcResult, Phase } from '@/components/transport/nfc';

export function NfcValidationResult({ phase, result }: { phase: Phase; result: NfcResult | null }) {
  return (
    <div className="min-h-[3rem] text-center">
      {phase === 'idle' && <p className="text-sm text-muted">Appuyez sur le cercle pour simuler le passage de votre téléphone devant le validateur.</p>}
      {phase === 'reading' && <p className="text-sm text-muted">Communication avec le validateur (simulation)…</p>}
      {result && (phase === 'success' || phase === 'failed') && (
        <p className={cn('text-sm font-medium', phase === 'success' ? 'text-emerald-600 dark:text-emerald-400' : 'text-red-600 dark:text-red-400')}>{result.message}</p>
      )}
    </div>
  );
}
