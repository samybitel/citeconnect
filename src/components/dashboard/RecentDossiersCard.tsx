import type { Document, Dossier, Procedure } from '@prisma/client';
import Link from 'next/link';
import { FileText } from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { EmptyState } from '@/components/ui/EmptyState';
import { StatusBadge } from '@/components/ui/StatusBadge';

export function RecentDossiersCard({ dossiers, documents }: {
  dossiers: (Dossier & { procedure: Procedure })[];
  documents: Document[];
}) {
  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between">
        <CardTitle className="flex items-center gap-2"><FileText className="h-4 w-4 text-brand-500" /> Dernières démarches</CardTitle>
        <Link href="/services/dossiers" className="text-sm font-medium text-brand-600 hover:underline dark:text-brand-400">Tout voir</Link>
      </CardHeader>
      <CardContent className="space-y-3">
        {dossiers.length === 0 ? (
          <EmptyState icon={<FileText className="h-5 w-5" />} title="Aucune démarche" description="Commencez une démarche depuis l’espace service public." action={<Link href="/services" className="text-sm font-medium text-brand-600 hover:underline">Explorer les services</Link>} className="py-8" />
        ) : (
          dossiers.map((d) => (
            <Link key={d.id} href="/services/dossiers" className="flex items-center gap-3 rounded-xl border border-slate-200/70 p-3 transition-colors hover:bg-slate-50 dark:border-[#24304a] dark:hover:bg-[#172138]">
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-medium text-slate-800 dark:text-slate-100">{d.procedure.title}</p>
                <p className="truncate text-xs text-muted">Réf. {d.reference}</p>
              </div>
              <StatusBadge kind="dossier" status={d.status} />
            </Link>
          ))
        )}
        {documents.length > 0 && (
          <div className="border-t border-slate-200/70 pt-3 dark:border-[#24304a]">
            <p className="mb-2 text-xs font-medium uppercase tracking-wide text-muted">Documents récents</p>
            <div className="flex flex-wrap gap-2">
              {documents.map((doc) => (
                <Link key={doc.id} href="/account/documents" className="inline-flex items-center gap-1.5 rounded-lg bg-slate-100 px-2.5 py-1 text-xs font-medium text-slate-600 hover:bg-slate-200 dark:bg-[#172138] dark:text-slate-300 dark:hover:bg-[#1c2740]">
                  <FileText className="h-3.5 w-3.5" /> {doc.label}
                </Link>
              ))}
            </div>
          </div>
        )}
      </CardContent>
    </Card>
  );
}
