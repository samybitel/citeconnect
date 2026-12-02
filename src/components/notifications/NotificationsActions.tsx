'use client';

import { CheckCheck, Trash2 } from 'lucide-react';
import { Button } from '@/components/ui/Button';

export function NotificationsActions({
  total,
  unread,
  busy,
  onMarkAllRead,
  onRequestClear,
}: {
  total: number;
  unread: number;
  busy: boolean;
  onMarkAllRead: () => void;
  onRequestClear: () => void;
}) {
  return (
    <div className="flex items-center gap-2">
      <Button variant="outline" size="sm" onClick={onMarkAllRead} disabled={unread === 0 || busy}>
        <CheckCheck className="h-4 w-4" /> Tout marquer comme lu
      </Button>
      <Button variant="ghost" size="sm" onClick={onRequestClear} disabled={total === 0 || busy} className="text-red-600 hover:bg-red-50 dark:text-red-400 dark:hover:bg-red-950/40">
        <Trash2 className="h-4 w-4" /> Tout effacer
      </Button>
    </div>
  );
}
