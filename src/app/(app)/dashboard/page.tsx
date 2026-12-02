import { requireUser } from '@/lib/auth';
import { prisma } from '@/lib/db';
import { NotificationsCard } from '@/components/dashboard/NotificationsCard';
import { QuickCard } from '@/components/dashboard/QuickCard';
import { RecentDossiersCard } from '@/components/dashboard/RecentDossiersCard';
import { ServiceCategories } from '@/components/dashboard/ServiceCategories';
import { SubscriptionCard } from '@/components/dashboard/SubscriptionCard';
import { UpcomingAppointmentsCard } from '@/components/dashboard/UpcomingAppointmentsCard';
import { WelcomeBanner } from '@/components/dashboard/WelcomeBanner';

export const metadata = { title: 'Tableau de bord' };

export default async function DashboardPage() {
  const user = await requireUser();
  const now = new Date();

  const [appointments, subscription, notifications, dossiers, documents] = await Promise.all([
    prisma.appointment.findMany({ where: { userId: user.id, status: 'CONFIRMED', date: { gte: now } }, orderBy: { date: 'asc' }, take: 3 }),
    prisma.subscription.findFirst({ where: { userId: user.id, status: 'ACTIVE' }, include: { plan: true }, orderBy: { endDate: 'asc' } }),
    prisma.notification.findMany({ where: { userId: user.id }, orderBy: [{ read: 'asc' }, { createdAt: 'desc' }], take: 4 }),
    prisma.dossier.findMany({ where: { userId: user.id }, include: { procedure: true }, orderBy: { updatedAt: 'desc' }, take: 3 }),
    prisma.document.findMany({ where: { userId: user.id }, orderBy: { updatedAt: 'desc' }, take: 2 }),
  ]);

  return (
    <div className="space-y-6">
      {/* Bandeau de bienvenue */}
      <WelcomeBanner user={user} now={now} />

      {/* Accès rapide aux modules */}
      <section className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        <QuickCard href="/account" icon="user" index="01" title="Mon compte" desc="Profil, adresse et documents officiels." />
        <QuickCard href="/services" icon="scroll" index="02" title="Service public" desc="Démarches et prise de rendez-vous." />
        <QuickCard href="/transport" icon="bus" index="03" title="Transport" desc="Abonnements, tickets et NFC Express." />
      </section>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* Prochains rendez-vous */}
        <UpcomingAppointmentsCard appointments={appointments} />
        {/* Abonnement transport */}
        <SubscriptionCard subscription={subscription} />
        {/* Notifications */}
        <NotificationsCard notifications={notifications} />
        {/* Démarches en cours */}
        <RecentDossiersCard dossiers={dossiers} documents={documents} />
      </div>

      {/* Catégories de services */}
      <ServiceCategories />
    </div>
  );
}
