'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import { Trash2, Upload } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { PageLoader } from '@/components/ui/Spinner';
import { useToast } from '@/components/ui/Toast';
import { DocumentsEmptyState } from '@/components/account/DocumentsEmptyState';
import { DocumentsList } from '@/components/account/DocumentsList';
import { DocumentPreviewModal } from '@/components/account/DocumentPreviewModal';
import { UploadDocumentModal } from '@/components/account/UploadDocumentModal';
import { api, errorMessage } from '@/lib/client';
import type { Doc } from '@/components/account/documents';

export default function DocumentsPage() {
  const router = useRouter();
  const toast = useToast();
  const [docs, setDocs] = useState<Doc[] | null>(null);
  const [uploadOpen, setUploadOpen] = useState(false);
  const [preview, setPreview] = useState<Doc | null>(null);
  const [toDelete, setToDelete] = useState<Doc | null>(null);
  const [deleting, setDeleting] = useState(false);
  const replaceRef = useRef<HTMLInputElement>(null);
  const replaceTarget = useRef<Doc | null>(null);

  const load = useCallback(async () => {
    try {
      const data = await api<{ documents: Doc[] }>('/api/documents');
      setDocs(data.documents);
    } catch (e) {
      toast.error('Erreur de chargement', errorMessage(e));
      setDocs([]);
    }
  }, [toast]);

  useEffect(() => {
    load();
  }, [load]);

  async function confirmDelete() {
    if (!toDelete) return;
    setDeleting(true);
    try {
      await api(`/api/documents/${toDelete.id}`, { method: 'DELETE' });
      toast.success('Document supprimé');
      setToDelete(null);
      await load();
      router.refresh();
    } catch (e) {
      toast.error('Erreur', errorMessage(e));
    } finally {
      setDeleting(false);
    }
  }

  function startReplace(doc: Doc) {
    replaceTarget.current = doc;
    replaceRef.current?.click();
  }

  async function onReplaceFile(file: File | undefined) {
    const doc = replaceTarget.current;
    if (!file || !doc) return;
    try {
      const fd = new FormData();
      fd.append('file', file);
      await api(`/api/documents/${doc.id}/replace`, { method: 'POST', body: fd });
      toast.success('Document remplacé', 'Il repasse en attente de vérification.');
      await load();
      router.refresh();
    } catch (e) {
      toast.error('Erreur', errorMessage(e));
    } finally {
      replaceTarget.current = null;
      if (replaceRef.current) replaceRef.current.value = '';
    }
  }

  return (
    <div>
      <PageHeader
        title="Documents officiels"
        description="Espace sécurisé : vos documents restent privés et ne sont jamais publics."
        back={{ href: '/account', label: 'Mon compte' }}
        action={<Button onClick={() => setUploadOpen(true)}><Upload className="h-4 w-4" /> Déposer un document</Button>}
      />

      <input ref={replaceRef} type="file" accept="image/png,image/jpeg,image/webp,application/pdf" className="hidden" onChange={(e) => onReplaceFile(e.target.files?.[0])} />

      {docs === null ? (
        <PageLoader />
      ) : docs.length === 0 ? (
        <DocumentsEmptyState onUpload={() => setUploadOpen(true)} />
      ) : (
        <DocumentsList docs={docs} onPreview={setPreview} onReplace={startReplace} onDelete={setToDelete} />
      )}

      <UploadDocumentModal open={uploadOpen} onClose={() => setUploadOpen(false)} onDone={async () => { await load(); router.refresh(); }} />

      {/* Aperçu */}
      <DocumentPreviewModal doc={preview} onClose={() => setPreview(null)} />

      {/* Suppression */}
      <Modal open={!!toDelete} onClose={() => setToDelete(null)} title="Supprimer le document" size="sm" footer={
        <>
          <Button variant="ghost" onClick={() => setToDelete(null)}>Annuler</Button>
          <Button variant="danger" loading={deleting} onClick={confirmDelete}><Trash2 className="h-4 w-4" /> Supprimer</Button>
        </>
      }>
        <p className="text-sm text-slate-600 dark:text-slate-300">
          Supprimer définitivement « {toDelete?.label} » ? Le fichier sera effacé du stockage sécurisé. Cette action est irréversible.
        </p>
      </Modal>
    </div>
  );
}
