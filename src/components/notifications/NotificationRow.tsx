'use client';

import { Trash2 } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { cn } from '@/lib/utils';
import { relativeTime, TYPE_META, type NotificationItem } from '@/components/notifications/notifications';

export function NotificationRow({
  notification,
  onOpen,
  onRemove,
}: {
  notification: NotificationItem;
  onOpen: (n: NotificationItem) => void;
  onRemove: (id: string) => void;
}) {
  const meta = TYPE_META[notification.type] ?? TYPE_META.SYSTEM;
  const Icon = meta.icon;
  return (
    <li className={cn('relative flex gap-3 p-4 transition-colors sm:gap-4 sm:p-5', !notification.read && 'bg-brand-50/50 dark:bg-brand-950/20')}>
      {!notification.read && <span className="absolute inset-y-0 left-0 w-1 bg-brand-500" aria-hidden />}
      <div className={cn('flex h-10 w-10 shrink-0 items-center justify-center rounded-xl', meta.circle)}>
        <Icon className="h-5 w-5" />
      </div>
      <button type="button" onClick={() => onOpen(notification)} className="min-w-0 flex-1 text-left">
        <div className="flex flex-wrap items-center gap-2">
          <p className={cn('text-sm', notification.read ? 'font-medium text-slate-700 dark:text-slate-200' : 'font-semibold text-navy dark:text-white')}>{notification.title}</p>
          {notification.isDemo && <Badge tone="warning">Fictif</Badge>}
          {!notification.read && <span className="h-2 w-2 rounded-full bg-brand-500" aria-label="Non lue" />}
        </div>
        <p className="mt-0.5 text-sm text-muted">{notification.body}</p>
        <p className="mt-1 text-xs text-slate-400 dark:text-slate-500">
          {relativeTime(notification.createdAt)}
          {notification.link && <span className="ml-1 text-brand-600 dark:text-brand-400">· Ouvrir</span>}
        </p>
      </button>
      <button
        type="button"
        onClick={() => onRemove(notification.id)}
        className="focus-ring h-8 w-8 shrink-0 rounded-lg text-slate-400 transition-colors hover:bg-red-50 hover:text-red-600 dark:hover:bg-red-950/40 dark:hover:text-red-400"
        aria-label={`Supprimer la notification « ${notification.title} »`}
      >
        <Trash2 className="mx-auto h-4 w-4" />
      </button>
    </li>
  );
}
