'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { LogOut } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/Card';
import { useToast } from '@/components/ui/Toast';
import { api } from '@/lib/client';

export function LogoutCard() {
  const router = useRouter();
  const toast = useToast();
  const [loggingOut, setLoggingOut] = useState(false);

  async function logout() {
    setLoggingOut(true);
    try {
      await api('/api/auth/logout', { method: 'POST' });
      toast.success('Déconnexion', 'À bientôt sur CiteConnect.');
    } catch {
      // On force la déconnexion côté client même si l'appel échoue.
    } finally {
      router.push('/login');
      router.refresh();
    }
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2"><LogOut className="h-4 w-4 text-brand-500" /> Déconnexion</CardTitle>
        <CardDescription>Fermer votre session sur cet appareil.</CardDescription>
      </CardHeader>
      <CardContent>
        <Button variant="danger" loading={loggingOut} onClick={logout}><LogOut className="h-4 w-4" /> Se déconnecter</Button>
      </CardContent>
    </Card>
  );
}
