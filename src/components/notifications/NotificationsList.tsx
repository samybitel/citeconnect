'use client';

import { NotificationRow } from '@/components/notifications/NotificationRow';
import type { NotificationItem } from '@/components/notifications/notifications';

export function NotificationsList({
  items,
  onOpen,
  onRemove,
}: {
  items: NotificationItem[];
  onOpen: (n: NotificationItem) => void;
  onRemove: (id: string) => void;
}) {
  return (
    <ul className="card divide-y divide-slate-200/70 overflow-hidden dark:divide-[#24304a]">
      {items.map((n) => (
        <NotificationRow key={n.id} notification={n} onOpen={onOpen} onRemove={onRemove} />
      ))}
    </ul>
  );
}
