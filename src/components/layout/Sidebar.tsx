'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Bell, LogOut, Moon, Sun } from 'lucide-react';
import { APP_NAME } from '@/lib/constants';
import { cn } from '@/lib/utils';
import { Icon } from '@/components/icons';
import { BrandMark } from '@/components/BrandMark';
import { Avatar } from '@/components/ui/Avatar';
import { useTheme } from '@/components/ui/ThemeProvider';
import { isActive, NAV } from './nav';
import type { ShellUser } from './AppShell';

export function Sidebar({
  user,
  unread,
  onLogout,
  isLoggingOut,
}: {
  user: ShellUser;
  unread: number;
  onLogout: () => void;
  isLoggingOut: boolean;
}) {
  const pathname = usePathname();
  const { theme, toggle } = useTheme();
  const avatarSrc = user.avatarPath ? '/api/account/avatar' : undefined;

  return (
    /* Sidebar desktop */
    <aside className="fixed inset-y-0 left-0 z-30 hidden w-[260px] flex-col border-r border-slate-200/80 bg-white dark:border-[#1c2740] dark:bg-[#0d1526] lg:flex">
      <Link href="/dashboard" className="flex items-center gap-2.5 px-5 py-5">
        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-brand-500 to-navy text-white shadow-sm">
          <BrandMark className="h-5 w-5" />
        </div>
        <span className="text-lg font-bold tracking-tight text-navy dark:text-white">{APP_NAME}</span>
      </Link>

      <nav className="flex-1 space-y-1 px-3 py-2">
        {NAV.map((item) => {
          const active = isActive(pathname, item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              className={cn(
                'focus-ring flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-colors',
                active
                  ? 'bg-brand-50 text-brand-700 dark:bg-brand-950 dark:text-brand-200'
                  : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-[#172138]',
              )}
            >
              <Icon name={item.icon} className="h-[18px] w-[18px]" />
              {item.label}
            </Link>
          );
        })}

        <div className="my-3 border-t border-slate-200/80 dark:border-[#1c2740]" />

        <Link
          href="/notifications"
          className={cn(
            'focus-ring flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-colors',
            isActive(pathname, '/notifications')
              ? 'bg-brand-50 text-brand-700 dark:bg-brand-950 dark:text-brand-200'
              : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-[#172138]',
          )}
        >
          <Bell className="h-[18px] w-[18px]" />
          Notifications
          {unread > 0 && (
            <span className="ml-auto flex h-5 min-w-5 items-center justify-center rounded-full bg-brand-600 px-1.5 text-xs font-semibold text-white">
              {unread}
            </span>
          )}
        </Link>
      </nav>

      <div className="border-t border-slate-200/80 p-3 dark:border-[#1c2740]">
        <div className="flex items-center gap-3 rounded-xl px-2 py-2">
          <Avatar src={avatarSrc} firstName={user.firstName} lastName={user.lastName} size="sm" />
          <div className="min-w-0 flex-1">
            <p className="truncate text-sm font-medium text-slate-800 dark:text-slate-100">{user.firstName} {user.lastName}</p>
            <p className="truncate text-xs text-muted">{user.email}</p>
          </div>
        </div>
        <div className="mt-2 flex items-center gap-2">
          <button onClick={toggle} className="focus-ring flex flex-1 items-center justify-center gap-2 rounded-xl border border-slate-200 px-3 py-2 text-xs font-medium text-slate-600 hover:bg-slate-100 dark:border-[#24304a] dark:text-slate-300 dark:hover:bg-[#172138]">
            {theme === 'dark' ? <Sun className="h-3.5 w-3.5" /> : <Moon className="h-3.5 w-3.5" />}
            {theme === 'dark' ? 'Clair' : 'Sombre'}
          </button>
          <button onClick={onLogout} disabled={isLoggingOut} className="focus-ring flex items-center justify-center gap-2 rounded-xl border border-slate-200 px-3 py-2 text-xs font-medium text-red-600 hover:bg-red-50 dark:border-[#24304a] dark:text-red-400 dark:hover:bg-red-950/40">
            <LogOut className="h-3.5 w-3.5" /> Quitter
          </button>
        </div>
      </div>
    </aside>
  );
}
