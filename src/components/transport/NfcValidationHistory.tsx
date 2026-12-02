'use client';

import { Icon } from '@/components/icons';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { modeMeta } from '@/lib/constants';
import { cn, formatDateTime } from '@/lib/utils';
import type { Validation } from '@/components/transport/nfc';

export function NfcValidationHistory({ history }: { history: Validation[] }) {
  return (
    <Card>
      <CardHeader>
        <CardTitle>Historique des validations</CardTitle>
      </CardHeader>
      <CardContent>
        {history.length === 0 ? (
          <p className="py-6 text-center text-sm text-muted">Aucune validation pour le moment.</p>
        ) : (
          <div className="divide-y divide-slate-200/70 dark:divide-[#24304a]">
            {history.map((v) => (
              <div key={v.id} className="flex items-center gap-3 py-3">
                <div className={cn('flex h-10 w-10 shrink-0 items-center justify-center rounded-xl', v.status === 'SUCCESS' ? 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-300' : 'bg-red-50 text-red-600 dark:bg-red-950/60 dark:text-red-300')}>
                  <Icon name={modeMeta(v.mode as never).icon} className="h-5 w-5" />
                </div>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-medium text-slate-800 dark:text-slate-100">{v.line} · {v.stop}</p>
                  <p className="truncate text-xs text-muted">{v.message} · {formatDateTime(v.createdAt)}</p>
                </div>
                <Badge tone={v.status === 'SUCCESS' ? 'success' : 'danger'}>{v.status === 'SUCCESS' ? 'Validé' : 'Refusé'}</Badge>
              </div>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
