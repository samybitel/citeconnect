'use client';

import { FilterTab } from '@/components/notifications/FilterTab';

export function NotificationFilters({
  filter,
  total,
  unread,
  onChange,
}: {
  filter: 'all' | 'unread';
  total: number;
  unread: number;
  onChange: (f: 'all' | 'unread') => void;
}) {
  return (
    <div className="inline-flex rounded-xl border border-slate-200 bg-white p-1 dark:border-[#24304a] dark:bg-[#0d1526]">
      <FilterTab active={filter === 'all'} onClick={() => onChange('all')}>
        Toutes <span className="ml-1 text-xs text-muted">{total}</span>
      </FilterTab>
      <FilterTab active={filter === 'unread'} onClick={() => onChange('unread')}>
        Non lues <span className="ml-1 text-xs text-muted">{unread}</span>
      </FilterTab>
    </div>
  );
}
