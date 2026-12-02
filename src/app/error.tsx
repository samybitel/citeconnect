'use client';

import { Button } from '@/components/ui/Button';

/**
 * Filet de sécurité des pages : sans ce fichier, Next affiche son overlay de production,
 * qui renvoie l'identifiant technique de l'erreur au visiteur.
 */
export default function PageError({ reset }: { error: Error; reset: () => void }) {
  return (
    <div className="flex min-h-[50vh] flex-col items-center justify-center gap-4 px-6 text-center">
      <h1 className="text-xl font-semibold text-slate-900 dark:text-slate-100">Page momentanément indisponible</h1>
      <p className="max-w-md text-sm text-muted">
        Une erreur est survenue en chargeant cette page. Vos données ne sont pas perdues, réessayez.
      </p>
      <Button onClick={reset}>Réessayer</Button>
    </div>
  );
}
