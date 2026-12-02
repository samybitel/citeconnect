/**
 * Emblème CiteConnect : mairie (fronton + colonnes) sur une ligne de transport
 * (courbe en « C » et arrêt). Single-color (currentColor) pour s'adapter aux
 * en-têtes clairs/sombres ; la version couleur est dans public/favicon.svg.
 */
export function BrandMark({ className }: { className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      className={className}
      fill="none"
      stroke="currentColor"
      strokeWidth={1.7}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
    >
      {/* Fronton de la mairie */}
      <path d="M12 3.2 19.5 8h-15z" fill="currentColor" stroke="none" />
      {/* Colonnes */}
      <path d="M6.5 9.2v5M12 9.2v5M17.5 9.2v5" />
      {/* Socle */}
      <path d="M4.8 14.2h14.4" />
      {/* Ligne de transport en courbe + arrêt */}
      <path d="M4 20c3.5-2.6 12.5-2.6 16 0" />
      <circle cx="18.6" cy="19.4" r="1.5" fill="currentColor" stroke="none" />
    </svg>
  );
}
