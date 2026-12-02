'use client';

import Link from 'next/link';
import { Bell, Moon, Sun } from 'lucide-react';
import { APP_NAME } from '@/lib/constants';
import { BrandMark } from '@/components/BrandMark';
import { useTheme } from '@/components/ui/ThemeProvider';
import { UserMenu } from './UserMenu';
import type { ShellUser } from './AppShell';

export function TopBar({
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
  const { theme, toggle } = useTheme();

  return (
    <header className="sticky top-0 z-20 border-b border-slate-200/80 bg-white/85 backdrop-blur dark:border-[#1c2740] dark:bg-[#0d1526]/85">
      <div className="mx-auto flex h-16 max-w-6xl items-center gap-3 px-4 lg:px-8">
        <Link href="/dashboard" className="flex items-center gap-2 lg:hidden">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-gradient-to-br from-brand-500 to-navy text-white">
            <BrandMark className="h-4 w-4" />
          </div>
          <span className="text-base font-bold text-navy dark:text-white">{APP_NAME}</span>
        </Link>

        <div className="ml-auto flex items-center gap-1.5">
          <button onClick={toggle} className="focus-ring rounded-xl p-2.5 text-slate-500 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-[#172138] lg:hidden" aria-label="Changer de thème">
            {theme === 'dark' ? <Sun className="h-5 w-5" /> : <Moon className="h-5 w-5" />}
          </button>

          <Link href="/notifications" className="focus-ring relative rounded-xl p-2.5 text-slate-500 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-[#172138]" aria-label={`Notifications${unread ? ` (${unread} non lues)` : ''}`}>
            <Bell className="h-5 w-5" />
            {unread > 0 && (
              <span className="absolute right-1.5 top-1.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-red-500 px-1 text-[10px] font-bold text-white">
                {unread > 9 ? '9+' : unread}
              </span>
            )}
          </Link>

          <UserMenu user={user} onLogout={onLogout} isLoggingOut={isLoggingOut} />
        </div>
      </div>
    </header>
  );
}
