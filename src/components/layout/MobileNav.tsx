'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { cn } from '@/lib/utils';
import { Icon } from '@/components/icons';
import { isActive, NAV } from './nav';

export function MobileNav() {
  const pathname = usePathname();

  return (
    <nav className="fixed inset-x-0 bottom-0 z-30 border-t border-slate-200/80 bg-white/95 pb-[env(safe-area-inset-bottom)] backdrop-blur dark:border-[#1c2740] dark:bg-[#0d1526]/95 lg:hidden">
      <div className="mx-auto grid max-w-md grid-cols-4">
        {NAV.map((item) => {
          const active = isActive(pathname, item.href);
          return (
            <Link key={item.href} href={item.href} className={cn('flex flex-col items-center gap-1 py-2.5 text-[11px] font-medium transition-colors', active ? 'text-brand-600 dark:text-brand-400' : 'text-slate-400 dark:text-slate-500')}>
              <Icon name={item.icon} className={cn('h-[22px] w-[22px]', active && 'scale-110')} />
              {item.short}
            </Link>
          );
        })}
      </div>
    </nav>
  );
}
