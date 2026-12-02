'use client';

import { useCallback, useEffect, useState } from 'react';
import { AlertTriangle, Globe, LogOut, Monitor } from 'lucide-react';
import { deviceLabel, type SessionInfo } from '@/components/account/sessions';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/Card';
import { Modal } from '@/components/ui/Modal';
import { PageLoader } from '@/components/ui/Spinner';
import { useToast } from '@/components/ui/Toast';
import { api, errorMessage } from '@/lib/client';
import { formatDateTime } from '@/lib/utils';

export function SessionsCard() {
  const toast = useToast();
  const [sessions, setSessions] = useState<SessionInfo[] | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [revoking, setRevoking] = useState(false);

  const load = useCallback(async () => {
    try {
      const data = await api<{ sessions: SessionInfo[] }>('/api/auth/sessions');
      setSessions(data.sessions);
    } catch (e) {
      toast.error('Erreur de chargement', errorMessage(e));
      setSessions([]);
    }
  }, [toast]);

  useEffect(() => {
    load();
  }, [load]);

  async function revokeOthers() {
    setRevoking(true);
    try {
      await api('/api/auth/sessions', { method: 'DELETE' });
      toast.success('Sessions révoquées', 'Les autres appareils ont été déconnectés.');
      setConfirmOpen(false);
      await load();
    } catch (e) {
      toast.error('Erreur', errorMessage(e));
    } finally {
      setRevoking(false);
    }
  }

  const others = sessions?.filter((s) => !s.current).length ?? 0;

  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between">
        <div className="flex flex-col gap-1">
          <CardTitle className="flex items-center gap-2"><Monitor className="h-4 w-4 text-brand-500" /> Sessions actives</CardTitle>
          <CardDescription>Les appareils actuellement connectés à votre compte.</CardDescription>
        </div>
        {others > 0 && (
          <Button variant="outline" size="sm" onClick={() => setConfirmOpen(true)}><LogOut className="h-3.5 w-3.5" /> Déconnecter les autres</Button>
        )}
      </CardHeader>
      <CardContent>
        {sessions === null ? (
          <PageLoader />
        ) : (
          <div className="space-y-2">
            {sessions.map((s) => {
              const device = deviceLabel(s.userAgent);
              return (
                <div key={s.id} className="flex items-center gap-3 rounded-xl border border-slate-200/70 px-4 py-3 dark:border-[#24304a]">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-slate-100 text-slate-500 dark:bg-[#172138] dark:text-slate-300">
                    {device.icon}
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <p className="truncate text-sm font-medium text-slate-800 dark:text-slate-100">{device.label}</p>
                      {s.current && <Badge tone="success">Cet appareil</Badge>}
                    </div>
                    <p className="mt-0.5 flex flex-wrap items-center gap-x-2 text-xs text-muted">
                      <span className="inline-flex items-center gap-1"><Globe className="h-3 w-3" /> {s.ip ?? 'IP inconnue'}</span>
                      <span>· Connecté le {formatDateTime(s.createdAt)}</span>
                    </p>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </CardContent>

      <Modal open={confirmOpen} onClose={() => setConfirmOpen(false)} title="Déconnecter les autres sessions" size="sm" footer={
        <>
          <Button variant="ghost" onClick={() => setConfirmOpen(false)}>Annuler</Button>
          <Button variant="danger" loading={revoking} onClick={revokeOthers}><LogOut className="h-4 w-4" /> Déconnecter</Button>
        </>
      }>
        <div className="flex gap-3">
          <AlertTriangle className="h-5 w-5 shrink-0 text-amber-500" />
          <p className="text-sm text-slate-600 dark:text-slate-300">
            {others} autre{others > 1 ? 's' : ''} session{others > 1 ? 's' : ''} sera{others > 1 ? 'ont' : ''} déconnectée{others > 1 ? 's' : ''}. Votre session actuelle reste active.
          </p>
        </div>
      </Modal>
    </Card>
  );
}
