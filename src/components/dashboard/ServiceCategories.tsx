import Link from 'next/link';
import { SERVICE_CATEGORIES } from '@/lib/constants';
import { Icon } from '@/components/icons';

export function ServiceCategories() {
  return (
    <section>
      <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-muted">Services publics</h2>
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {SERVICE_CATEGORIES.map((c) => (
          <Link key={c.id} href={`/services/${c.slug}`} className="card flex flex-col gap-2 p-4 transition-shadow hover:shadow-card-hover">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-50 text-brand-600 dark:bg-brand-950 dark:text-brand-300">
              <Icon name={c.icon} className="h-5 w-5" />
            </div>
            <p className="text-sm font-semibold text-slate-800 dark:text-slate-100">{c.label}</p>
            <p className="text-xs text-muted">{c.short}</p>
          </Link>
        ))}
      </div>
    </section>
  );
}
