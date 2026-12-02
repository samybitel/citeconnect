'use client';

import { Bell } from 'lucide-react';
import { EmptyState } from '@/components/ui/EmptyState';

export function NotificationsEmptyState({ filter }: { filter: 'all' | 'unread' }) {
  return (
    <EmptyState
      icon={<Bell className="h-6 w-6" />}
      title={filter === 'unread' ? 'Aucune notification non lue' : 'Aucune notification'}
      description={filter === 'unread' ? 'Vous êtes à jour. Revenez plus tard pour vos prochaines alertes.' : 'Vos alertes de rendez-vous, démarches et transport apparaîtront ici.'}
    />
  );
}
