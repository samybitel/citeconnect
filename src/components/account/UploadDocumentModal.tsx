'use client';

import { useRef, useState, type FormEvent } from 'react';
import { FileText, Upload } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { FieldError, FieldHint, Input, Label } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { Select } from '@/components/ui/Select';
import { useToast } from '@/components/ui/Toast';
import { api, ClientApiError, errorMessage } from '@/lib/client';
import { fmtSize } from '@/components/account/documents';

export function UploadDocumentModal({ open, onClose, onDone }: { open: boolean; onClose: () => void; onDone: () => Promise<void> }) {
  const toast = useToast();
  const [file, setFile] = useState<File | null>(null);
  const [type, setType] = useState('CNI');
  const [label, setLabel] = useState('Carte nationale d’identité');
  const [number, setNumber] = useState('');
  const [expiresAt, setExpiresAt] = useState('');
  const [saving, setSaving] = useState(false);
  const [issues, setIssues] = useState<Record<string, string>>({});
  const [error, setError] = useState<string | null>(null);
  const inputRef = useRef<HTMLInputElement>(null);

  function pickType(t: string) {
    setType(t);
    setLabel(t === 'CNI' ? 'Carte nationale d’identité' : t === 'PASSPORT' ? 'Passeport' : 'Autre document');
  }

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setIssues({});
    setError(null);
    if (!file) {
      setError('Veuillez choisir un fichier.');
      return;
    }
    setSaving(true);
    try {
      const fd = new FormData();
      fd.append('file', file);
      fd.append('type', type);
      fd.append('label', label);
      fd.append('documentNumber', number);
      fd.append('expiresAt', expiresAt);
      await api('/api/documents', { method: 'POST', body: fd });
      toast.success('Document déposé', 'Il est en attente de vérification.');
      setFile(null);
      setNumber('');
      setExpiresAt('');
      onClose();
      await onDone();
    } catch (err) {
      if (err instanceof ClientApiError && err.issues) setIssues(err.issues);
      else setError(errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <Modal open={open} onClose={onClose} title="Déposer un document" footer={
      <>
        <Button variant="ghost" onClick={onClose}>Annuler</Button>
        <Button form="upload-form" type="submit" loading={saving}><Upload className="h-4 w-4" /> Déposer</Button>
      </>
    }>
      <form id="upload-form" onSubmit={onSubmit} className="space-y-4" noValidate>
        {error && <div className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300">{error}</div>}

        <button
          type="button"
          onClick={() => inputRef.current?.click()}
          className="focus-ring flex w-full flex-col items-center gap-2 rounded-2xl border-2 border-dashed border-slate-300 px-4 py-8 text-center hover:border-brand-400 hover:bg-brand-50/40 dark:border-[#2c3a58] dark:hover:bg-brand-950/20"
        >
          {file ? (
            <>
              <FileText className="h-8 w-8 text-brand-500" />
              <span className="text-sm font-medium text-slate-700 dark:text-slate-200">{file.name}</span>
              <span className="text-xs text-muted">{fmtSize(file.size)} · cliquez pour changer</span>
            </>
          ) : (
            <>
              <Upload className="h-8 w-8 text-slate-400" />
              <span className="text-sm font-medium text-slate-700 dark:text-slate-200">Cliquez pour choisir un fichier</span>
              <span className="text-xs text-muted">PNG, JPEG, WebP ou PDF · 8 Mo max</span>
            </>
          )}
        </button>
        <input ref={inputRef} type="file" accept="image/png,image/jpeg,image/webp,application/pdf" className="hidden" onChange={(e) => setFile(e.target.files?.[0] ?? null)} />

        <div>
          <Label htmlFor="d-type">Type de document</Label>
          <Select id="d-type" value={type} onChange={(e) => pickType(e.target.value)}>
            <option value="CNI">Carte nationale d’identité</option>
            <option value="PASSPORT">Passeport</option>
            <option value="OTHER">Autre document</option>
          </Select>
        </div>
        <div>
          <Label htmlFor="d-label">Libellé</Label>
          <Input id="d-label" value={label} onChange={(e) => setLabel(e.target.value)} invalid={!!issues.label} />
          <FieldError>{issues.label}</FieldError>
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div>
            <Label htmlFor="d-number">Numéro (optionnel)</Label>
            <Input id="d-number" value={number} onChange={(e) => setNumber(e.target.value)} />
          </div>
          <div>
            <Label htmlFor="d-exp">Expiration (optionnel)</Label>
            <Input id="d-exp" type="date" value={expiresAt} onChange={(e) => setExpiresAt(e.target.value)} />
          </div>
        </div>
        <FieldHint>Le document sera stocké de façon privée et soumis à vérification par nos services.</FieldHint>
      </form>
    </Modal>
  );
}
