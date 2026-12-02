'use client';

import { useState, type ReactNode } from 'react';
import { useRouter } from 'next/navigation';
import { api } from '@/lib/client';
import { MobileNav } from './MobileNav';
import { Sidebar } from './Sidebar';
import { TopBar } from './TopBar';

export interface ShellUser {
  id: string;
  firstName: string;
  lastName: string;
  email: string;
  username: string;
  avatarPath: string | null;
  isDemo: boolean;
}

export function AppShell({ user, unread, children }: { user: ShellUser; unread: number; children: ReactNode }) {
  const router = useRouter();
  const [loggingOut, setLoggingOut] = useState(false);

  async function logout() {
    setLoggingOut(true);
    try {
      await api('/api/auth/logout', { method: 'POST' });
    } finally {
      router.push('/login');
      router.refresh();
    }
  }

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-[#090e1a]">
      <Sidebar user={user} unread={unread} onLogout={logout} isLoggingOut={loggingOut} />

      {/* Zone principale */}
      <div className="lg:pl-[260px]">
        {/* Topbar */}
        <TopBar user={user} unread={unread} onLogout={logout} isLoggingOut={loggingOut} />

        {user.isDemo && (
          <div className="border-b border-amber-200/60 bg-amber-50 px-4 py-2 text-center text-xs text-amber-800 dark:border-amber-900/40 dark:bg-amber-950/30 dark:text-amber-300">
            Mode démonstration — les données affichées sont fictives.
          </div>
        )}

        <main className="mx-auto max-w-6xl px-4 py-6 pb-[calc(7rem+env(safe-area-inset-bottom))] lg:px-8 lg:pb-12">{children}</main>
      </div>

      {/* Barre de navigation inférieure (mobile) */}
      <MobileNav />
    </div>
  );
}
