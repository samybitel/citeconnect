import Link from 'next/link';
import { ArrowRight } from 'lucide-react';
import { Icon } from '@/components/icons';

export function QuickCard({ href, icon, index, title, desc }: { href: string; icon: string; index: string; title: string; desc: string }) {
  return (
    <Link href={href} className="card group flex items-center gap-4 p-5 transition-all hover:-translate-y-0.5 hover:shadow-card-hover">
      <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-brand-500 to-navy text-white shadow-sm">
        <Icon name={icon} className="h-6 w-6" />
      </div>
      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-2">
          <p className="font-semibold text-navy dark:text-white">{title}</p>
          <span className="text-xs font-semibold text-slate-300 dark:text-slate-600">{index}</span>
        </div>
        <p className="truncate text-xs text-muted">{desc}</p>
      </div>
      <ArrowRight className="h-4 w-4 shrink-0 text-slate-300 transition-transform group-hover:translate-x-1 group-hover:text-brand-500" />
    </Link>
  );
}
