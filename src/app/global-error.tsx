'use client';

/**
 * Dernier recours : utilisé quand le layout racine lui-même échoue.
 * Doit rendre son propre <html>, et n'affiche aucun détail technique.
 */
export default function GlobalError({ reset }: { error: Error & { digest?: string }; reset: () => void }) {
  return (
    <html lang="fr">
      <body style={{ margin: 0, background: '#f4f6fb' }}>
        <div style={{ minHeight: '60vh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: '1rem', fontFamily: 'system-ui, sans-serif', textAlign: 'center', padding: '1.5rem' }}>
          <h1 style={{ fontSize: '1.25rem', fontWeight: 600, color: '#0f172a' }}>Service momentanément indisponible</h1>
          <p style={{ fontSize: '0.875rem', color: '#475569', maxWidth: '28rem' }}>
            CiteConnect n&apos;a pas pu afficher cette page. Réessayez dans quelques instants.
          </p>
          <button
            type="button"
            onClick={reset}
            style={{ borderRadius: '0.75rem', border: '0', background: '#2553e8', color: '#fff', padding: '0.5rem 1rem', fontSize: '0.875rem', cursor: 'pointer' }}
          >
            Réessayer
          </button>
        </div>
      </body>
    </html>
  );
}
