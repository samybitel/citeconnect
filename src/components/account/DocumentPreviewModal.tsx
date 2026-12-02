'use client';

import { Badge } from '@/components/ui/Badge';
import { Modal } from '@/components/ui/Modal';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { DOCUMENT_TYPE_LABEL } from '@/lib/constants';
import type { Doc } from '@/components/account/documents';

export function DocumentPreviewModal({ doc, onClose }: { doc: Doc | null; onClose: () => void }) {
  return (
    <Modal open={!!doc} onClose={onClose} title={doc?.label ?? ''} size="lg">
      {doc && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <StatusBadge kind="document" status={doc.status} />
            <Badge tone="neutral">{DOCUMENT_TYPE_LABEL[doc.type] ?? doc.type}</Badge>
            {doc.isDemo && <Badge tone="warning">Document fictif</Badge>}
          </div>
          <div className="overflow-hidden rounded-xl border border-slate-200 bg-slate-50 dark:border-[#24304a] dark:bg-[#0d1526]">
            {doc.mimeType === 'application/pdf' ? (
              <iframe src={`/api/documents/${doc.id}/file`} title={doc.label} className="h-[60vh] w-full" />
            ) : (
              <img src={`/api/documents/${doc.id}/file`} alt={doc.label} className="mx-auto max-h-[60vh] object-contain" />
            )}
          </div>
          <p className="text-xs text-muted">
            Aperçu privé — ce fichier n’est accessible qu’à vous, via une route authentifiée.
          </p>
        </div>
      )}
    </Modal>
  );
}
