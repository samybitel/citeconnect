'use client';

import { useState, type ReactNode } from 'react';
import Link from 'next/link';
import { LogOut, ShieldCheck, User as UserIcon } from 'lucide-react';
import { Avatar } from '@/components/ui/Avatar';
import type { ShellUser } from './AppShell';

export function UserMenu({
  user,
  onLogout,
  isLoggingOut,
}: {
  user: ShellUser;
  onLogout: () => void;
  isLoggingOut: boolean;
}) {
  const [menuOpen, setMenuOpen] = useState(false);
  const avatarSrc = user.avatarPath ? '/api/account/avatar' : undefined;

  return (
    <div className="relative">
      <button onClick={() => setMenuOpen((o) => !o)} className="focus-ring flex items-center gap-2 rounded-xl p-1 pr-2 hover:bg-slate-100 dark:hover:bg-[#172138]" aria-label="Menu utilisateur" aria-expanded={menuOpen}>
        <Avatar src={avatarSrc} firstName={user.firstName} lastName={user.lastName} size="sm" />
      </button>
      {menuOpen && (
        <>
          <div className="fixed inset-0 z-30" onClick={() => setMenuOpen(false)} />
          <div className="absolute right-0 z-40 mt-2 w-60 animate-scale-in overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-pop dark:border-[#24304a] dark:bg-[#11192a]">
            <div className="border-b border-slate-200/80 px-4 py-3 dark:border-[#24304a]">
              <p className="text-sm font-semibold text-slate-800 dark:text-slate-100">{user.firstName} {user.lastName}</p>
              <p className="truncate text-xs text-muted">{user.email}</p>
              {user.isDemo && <span className="mt-1.5 inline-block rounded-full bg-amber-50 px-2 py-0.5 text-[10px] font-medium text-amber-700 dark:bg-amber-950/60 dark:text-amber-300">Compte de démonstration</span>}
            </div>
            <div className="p-1.5">
              <MenuLink href="/account" icon={<UserIcon className="h-4 w-4" />} onClick={() => setMenuOpen(false)}>Mon profil</MenuLink>
              <MenuLink href="/account/security" icon={<ShieldCheck className="h-4 w-4" />} onClick={() => setMenuOpen(false)}>Sécurité du compte</MenuLink>
              <button onClick={onLogout} disabled={isLoggingOut} className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-red-600 hover:bg-red-50 dark:text-red-400 dark:hover:bg-red-950/40">
                <LogOut className="h-4 w-4" /> Se déconnecter
              </button>
            </div>
          </div>
        </>
      )}
    </div>
  );
}

function MenuLink({ href, icon, children, onClick }: { href: string; icon: ReactNode; children: ReactNode; onClick: () => void }) {
  return (
    <Link href={href} onClick={onClick} className="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-[#172138]">
      {icon}
      {children}
    </Link>
  );
}
