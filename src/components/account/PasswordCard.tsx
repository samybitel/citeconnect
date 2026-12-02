'use client';

import { useState, type FormEvent } from 'react';
import { KeyRound, ShieldCheck } from 'lucide-react';
import { ToggleShow } from '@/components/account/ToggleShow';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/Card';
import { FieldError, FieldHint, Input, Label } from '@/components/ui/Input';
import { useToast } from '@/components/ui/Toast';
import { api, ClientApiError, errorMessage } from '@/lib/client';

export function PasswordCard() {
  const toast = useToast();
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [show, setShow] = useState(false);
  const [saving, setSaving] = useState(false);
  const [issues, setIssues] = useState<Record<string, string>>({});
  const [error, setError] = useState<string | null>(null);

  function localValidate() {
    const next: Record<string, string> = {};
    if (!currentPassword) next.currentPassword = 'Mot de passe actuel requis.';
    if (newPassword.length < 8) next.newPassword = 'Au moins 8 caractères.';
    else if (!/[A-Za-z]/.test(newPassword) || !/[0-9]/.test(newPassword)) next.newPassword = 'Au moins une lettre et un chiffre.';
    if (confirm !== newPassword) next.confirm = 'Les mots de passe ne correspondent pas.';
    setIssues(next);
    return Object.keys(next).length === 0;
  }

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setError(null);
    if (!localValidate()) return;
    setSaving(true);
    try {
      await api('/api/auth/password', { method: 'POST', body: JSON.stringify({ currentPassword, newPassword }) });
      toast.success('Mot de passe modifié', 'Les autres sessions ont été déconnectées.');
      setCurrentPassword('');
      setNewPassword('');
      setConfirm('');
      setIssues({});
    } catch (err) {
      if (err instanceof ClientApiError && err.issues) setIssues(err.issues);
      else setError(errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  const type = show ? 'text' : 'password';

  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2"><KeyRound className="h-4 w-4 text-brand-500" /> Mot de passe</CardTitle>
        <CardDescription>Choisissez un mot de passe robuste : au moins 8 caractères, une lettre et un chiffre.</CardDescription>
      </CardHeader>
      <CardContent>
        <form onSubmit={onSubmit} className="max-w-md space-y-4" noValidate>
          {error && <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300">{error}</div>}

          <div>
            <Label htmlFor="cur-pw">Mot de passe actuel</Label>
            <div className="relative">
              <Input id="cur-pw" type={type} autoComplete="current-password" value={currentPassword} onChange={(e) => setCurrentPassword(e.target.value)} invalid={!!issues.currentPassword} className="pr-11" />
              <ToggleShow show={show} onToggle={() => setShow((s) => !s)} />
            </div>
            <FieldError>{issues.currentPassword}</FieldError>
          </div>

          <div>
            <Label htmlFor="new-pw">Nouveau mot de passe</Label>
            <Input id="new-pw" type={type} autoComplete="new-password" value={newPassword} onChange={(e) => setNewPassword(e.target.value)} invalid={!!issues.newPassword} />
            <FieldError>{issues.newPassword}</FieldError>
          </div>

          <div>
            <Label htmlFor="conf-pw">Confirmer le nouveau mot de passe</Label>
            <Input id="conf-pw" type={type} autoComplete="new-password" value={confirm} onChange={(e) => setConfirm(e.target.value)} invalid={!!issues.confirm} />
            <FieldError>{issues.confirm}</FieldError>
          </div>

          <FieldHint>Par sécurité, toutes vos autres sessions seront déconnectées après le changement.</FieldHint>
          <Button type="submit" loading={saving}><ShieldCheck className="h-4 w-4" /> Mettre à jour le mot de passe</Button>
        </form>
      </CardContent>
    </Card>
  );
}
