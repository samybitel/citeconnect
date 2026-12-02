'use client';

import { BookUser, Eye, IdCard, RefreshCw, Trash2 } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { DOCUMENT_TYPE_LABEL } from '@/lib/constants';
import { formatDateShort, maskDocumentNumber } from '@/lib/utils';
import { fmtSize, type Doc } from '@/components/account/documents';

export function DocumentCard({ doc, onPreview, onReplace, onDelete }: {
  doc: Doc;
  onPreview: (doc: Doc) => void;
  onReplace: (doc: Doc) => void;
  onDelete: (doc: Doc) => void;
}) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start gap-3">
          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-50 text-brand-600 dark:bg-brand-950 dark:text-brand-300">
            {doc.type === 'PASSPORT' ? <BookUser className="h-5 w-5" /> : <IdCard className="h-5 w-5" />}
          </div>
          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-center gap-2">
              <p className="break-words font-semibold text-slate-800 dark:text-slate-100">{doc.label}</p>
              {doc.isDemo && <Badge tone="warning">Démo</Badge>}
            </div>
            <p className="text-xs text-muted">{DOCUMENT_TYPE_LABEL[doc.type] ?? doc.type}</p>
          </div>
          <StatusBadge kind="document" status={doc.status} />
        </div>

        <dl className="mt-4 space-y-1.5 text-sm">
          <div className="flex justify-between gap-2">
            <dt className="text-muted">Numéro</dt>
            <dd className="font-medium text-slate-700 dark:text-slate-200">{maskDocumentNumber(doc.documentNumber)}</dd>
          </div>
          <div className="flex justify-between gap-2">
            <dt className="text-muted">Expiration</dt>
            <dd className="text-slate-700 dark:text-slate-200">{doc.expiresAt ? formatDateShort(doc.expiresAt) : '—'}</dd>
          </div>
          <div className="flex justify-between gap-2">
            <dt className="text-muted">Fichier</dt>
            <dd className="truncate text-slate-700 dark:text-slate-200">{doc.fileName} · {fmtSize(doc.size)}</dd>
          </div>
        </dl>

        <div className="mt-4 flex flex-wrap gap-2">
          <Button variant="outline" size="sm" onClick={() => onPreview(doc)}><Eye className="h-3.5 w-3.5" /> Voir</Button>
          <Button variant="outline" size="sm" onClick={() => onReplace(doc)}><RefreshCw className="h-3.5 w-3.5" /> Remplacer</Button>
          <Button variant="ghost" size="sm" className="text-red-600 dark:text-red-400" onClick={() => onDelete(doc)}><Trash2 className="h-3.5 w-3.5" /> Supprimer</Button>
        </div>
      </CardContent>
    </Card>
  );
}
