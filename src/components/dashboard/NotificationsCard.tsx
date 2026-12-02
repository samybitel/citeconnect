import type { Notification } from '@prisma/client';
import Link from 'next/link';
import { Bell } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { EmptyState } from '@/components/ui/EmptyState';

export function NotificationsCard({ notifications }: { notifications: Notification[] }) {
  const unread = notifications.filter((n) => !n.read).length;

  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between">
        <CardTitle className="flex items-center gap-2">
          <Bell className="h-4 w-4 text-brand-500" /> Notifications
          {unread > 0 && <Badge tone="brand">{unread} non lues</Badge>}
        </CardTitle>
        <Link href="/notifications" className="text-sm font-medium text-brand-600 hover:underline dark:text-brand-400">Centre</Link>
      </CardHeader>
      <CardContent className="space-y-2">
        {notifications.length === 0 ? (
          <EmptyState icon={<Bell className="h-5 w-5" />} title="Aucune notification" className="py-8" />
        ) : (
          notifications.map((n) => (
            <Link key={n.id} href={n.link ?? '/notifications'} className="flex items-start gap-3 rounded-xl p-2.5 transition-colors hover:bg-slate-50 dark:hover:bg-[#172138]">
              <span className={`mt-1.5 h-2 w-2 shrink-0 rounded-full ${n.read ? 'bg-slate-300 dark:bg-slate-600' : 'bg-brand-500'}`} />
              <div className="min-w-0 flex-1">
                <p className={`truncate text-sm ${n.read ? 'text-slate-600 dark:text-slate-300' : 'font-semibold text-slate-800 dark:text-slate-100'}`}>{n.title}</p>
                <p className="truncate text-xs text-muted">{n.body}</p>
              </div>
            </Link>
          ))
        )}
      </CardContent>
    </Card>
  );
}
