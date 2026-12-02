'use client';

import { useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useToast } from '@/components/ui/Toast';
import { api, errorMessage } from '@/lib/client';
import { NotificationFilters } from '@/components/notifications/NotificationFilters';
import { NotificationsActions } from '@/components/notifications/NotificationsActions';
import { NotificationsClearModal } from '@/components/notifications/NotificationsClearModal';
import { NotificationsEmptyState } from '@/components/notifications/NotificationsEmptyState';
import { NotificationsList } from '@/components/notifications/NotificationsList';
import type { NotificationItem } from '@/components/notifications/notifications';

export type { NotificationItem } from '@/components/notifications/notifications';

export function NotificationsCenter({ initial }: { initial: NotificationItem[] }) {
  const router = useRouter();
  const toast = useToast();
  const [items, setItems] = useState<NotificationItem[]>(initial);
  const [filter, setFilter] = useState<'all' | 'unread'>('all');
  const [confirmClear, setConfirmClear] = useState(false);
  const [busy, setBusy] = useState(false);

  const unread = useMemo(() => items.filter((n) => !n.read).length, [items]);
  const visible = filter === 'unread' ? items.filter((n) => !n.read) : items;

  async function markRead(id: string, read = true) {
    setItems((prev) => prev.map((n) => (n.id === id ? { ...n, read } : n)));
    try {
      await api(`/api/notifications/${id}`, { method: 'PATCH', body: JSON.stringify({ read }) });
      router.refresh();
    } catch (e) {
      setItems((prev) => prev.map((n) => (n.id === id ? { ...n, read: !read } : n)));
      toast.error('Erreur', errorMessage(e));
    }
  }

  function open(n: NotificationItem) {
    if (!n.read) void markRead(n.id);
    if (n.link) router.push(n.link);
  }

  async function markAllRead() {
    setBusy(true);
    try {
      await api('/api/notifications/read-all', { method: 'POST' });
      setItems((prev) => prev.map((n) => ({ ...n, read: true })));
      router.refresh();
      toast.success('Notifications', 'Toutes les notifications sont marquées comme lues.');
    } catch (e) {
      toast.error('Erreur', errorMessage(e));
    } finally {
      setBusy(false);
    }
  }

  async function remove(id: string) {
    const snapshot = items;
    setItems((prev) => prev.filter((n) => n.id !== id));
    try {
      await api(`/api/notifications/${id}`, { method: 'DELETE' });
      router.refresh();
    } catch (e) {
      setItems(snapshot);
      toast.error('Erreur', errorMessage(e));
    }
  }

  async function clearAll() {
    setBusy(true);
    try {
      await api('/api/notifications', { method: 'DELETE' });
      setItems([]);
      setConfirmClear(false);
      router.refresh();
      toast.success('Notifications', 'Centre de notifications vidé.');
    } catch (e) {
      toast.error('Erreur', errorMessage(e));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <NotificationFilters filter={filter} total={items.length} unread={unread} onChange={setFilter} />
        <NotificationsActions
          total={items.length}
          unread={unread}
          busy={busy}
          onMarkAllRead={markAllRead}
          onRequestClear={() => setConfirmClear(true)}
        />
      </div>

      {visible.length === 0 ? (
        <NotificationsEmptyState filter={filter} />
      ) : (
        <NotificationsList items={visible} onOpen={open} onRemove={remove} />
      )}

      <NotificationsClearModal
        open={confirmClear}
        total={items.length}
        busy={busy}
        onClose={() => setConfirmClear(false)}
        onConfirm={clearAll}
      />
    </div>
  );
}
