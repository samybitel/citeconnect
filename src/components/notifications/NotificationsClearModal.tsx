'use client';

import { Trash2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';

export function NotificationsClearModal({
  open,
  total,
  busy,
  onClose,
  onConfirm,
}: {
  open: boolean;
  total: number;
  busy: boolean;
  onClose: () => void;
  onConfirm: () => void;
}) {
  return (
    <Modal
      open={open}
      onClose={onClose}
      title="Effacer toutes les notifications ?"
      size="sm"
      footer={
        <>
          <Button variant="ghost" onClick={onClose}>Annuler</Button>
          <Button variant="danger" loading={busy} onClick={onConfirm}><Trash2 className="h-4 w-4" /> Tout effacer</Button>
        </>
      }
    >
      <p className="text-sm text-muted">Cette action supprimera définitivement les {total} notifications de votre centre. Elle est irréversible.</p>
    </Modal>
  );
}
