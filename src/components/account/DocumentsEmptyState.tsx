'use client';

import { FileText, Upload } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { EmptyState } from '@/components/ui/EmptyState';

export function DocumentsEmptyState({ onUpload }: { onUpload: () => void }) {
  return (
    <EmptyState
      icon={<FileText className="h-5 w-5" />}
      title="Aucun document enregistré"
      description="Déposez votre carte nationale d’identité ou votre passeport pour les faire vérifier."
      action={<Button onClick={onUpload}><Upload className="h-4 w-4" /> Déposer un document</Button>}
    />
  );
}
