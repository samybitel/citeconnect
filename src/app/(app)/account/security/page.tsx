'use client';

import { LogoutCard } from '@/components/account/LogoutCard';
import { PasswordCard } from '@/components/account/PasswordCard';
import { SessionsCard } from '@/components/account/SessionsCard';
import { PageHeader } from '@/components/layout/PageHeader';

export default function SecurityPage() {
  return (
    <div>
      <PageHeader
        title="Sécurité du compte"
        description="Gérez votre mot de passe, vos sessions actives et la déconnexion."
        back={{ href: '/account', label: 'Mon compte' }}
      />
      <div className="space-y-6">
        <PasswordCard />
        <SessionsCard />
        <LogoutCard />
      </div>
    </div>
  );
}
