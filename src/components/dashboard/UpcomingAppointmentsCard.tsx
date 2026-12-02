import type { Appointment } from '@prisma/client';
import Link from 'next/link';
import { CalendarDays, ChevronRight } from 'lucide-react';
import { formatTime } from '@/lib/utils';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { EmptyState } from '@/components/ui/EmptyState';

export function UpcomingAppointmentsCard({ appointments }: { appointments: Appointment[] }) {
  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between">
        <CardTitle className="flex items-center gap-2"><CalendarDays className="h-4 w-4 text-brand-500" /> Prochains rendez-vous</CardTitle>
        <Link href="/services/appointments" className="text-sm font-medium text-brand-600 hover:underline dark:text-brand-400">Tout voir</Link>
      </CardHeader>
      <CardContent className="space-y-3">
        {appointments.length === 0 ? (
          <EmptyState icon={<CalendarDays className="h-5 w-5" />} title="Aucun rendez-vous à venir" description="Prenez rendez-vous avec un service municipal en quelques clics." action={<Link href="/services/appointments/new" className="text-sm font-medium text-brand-600 hover:underline">Prendre rendez-vous</Link>} className="py-8" />
        ) : (
          appointments.map((a) => (
            <Link key={a.id} href="/services/appointments" className="flex items-center gap-3 rounded-xl border border-slate-200/70 p-3 transition-colors hover:bg-slate-50 dark:border-[#24304a] dark:hover:bg-[#172138]">
              <div className="flex h-12 w-12 shrink-0 flex-col items-center justify-center rounded-xl bg-brand-50 text-brand-700 dark:bg-brand-950 dark:text-brand-200">
                <span className="text-base font-bold leading-none">{new Date(a.date).getDate()}</span>
                <span className="text-[10px] uppercase">{new Date(a.date).toLocaleDateString('fr-FR', { month: 'short' })}</span>
              </div>
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-medium text-slate-800 dark:text-slate-100">{a.serviceLabel}</p>
                <p className="truncate text-xs text-muted">{formatTime(a.date)} · {a.motif}</p>
              </div>
              <ChevronRight className="h-4 w-4 shrink-0 text-slate-300" />
            </Link>
          ))
        )}
      </CardContent>
    </Card>
  );
}
