'use client';

import { DocumentCard } from '@/components/account/DocumentCard';
import type { Doc } from '@/components/account/documents';

export function DocumentsList({ docs, onPreview, onReplace, onDelete }: {
  docs: Doc[];
  onPreview: (doc: Doc) => void;
  onReplace: (doc: Doc) => void;
  onDelete: (doc: Doc) => void;
}) {
  return (
    <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
      {docs.map((doc) => (
        <DocumentCard key={doc.id} doc={doc} onPreview={onPreview} onReplace={onReplace} onDelete={onDelete} />
      ))}
    </div>
  );
}
