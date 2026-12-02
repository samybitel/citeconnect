import type { SessionUser } from '@/lib/auth';
import { APP_NAME } from '@/lib/constants';
import { calcAge, formatDate, fullName, greeting } from '@/lib/utils';
import { Avatar } from '@/components/ui/Avatar';

export function WelcomeBanner({ user, now }: { user: SessionUser; now: Date }) {
  return (
    <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-brand-700 via-brand-800 to-navy p-6 text-white sm:p-8">
      <div className="absolute -right-16 -top-20 h-56 w-56 rounded-full bg-white/5" />
      <div className="absolute -bottom-24 right-24 h-48 w-48 rounded-full bg-white/5" />
      <div className="relative flex items-center gap-4">
        <Avatar src={user.avatarPath ? '/api/account/avatar' : undefined} firstName={user.firstName} lastName={user.lastName} size="lg" className="ring-white/20" />
        <div>
          <p className="text-sm text-white/70">{greeting()},</p>
          <h1 className="text-2xl font-bold tracking-tight sm:text-3xl">{fullName(user)}</h1>
          <p className="mt-1 text-sm text-white/70">
            {formatDate(now)} · {calcAge(user.birthDate)} ans · identifiant {user.username}
          </p>
        </div>
      </div>
      <p className="relative mt-5 max-w-lg text-sm text-white/80">
        Bienvenue sur {APP_NAME}. Retrouvez ci-dessous vos prochains rendez-vous, votre abonnement et vos démarches en cours.
      </p>
    </section>
  );
}
