/**
 * Validation de la destination après connexion (`?next=`).
 * Sans garde, `/login?next=https://phishing.example` renvoie l'utilisateur sur un site
 * externe depuis le domaine de la ville : vecteur d'hameçonnage classique.
 * Module sans dépendance serveur, donc utilisable côté client.
 */
export function safeNext(value: string | null | undefined, fallback = '/dashboard') {
  if (!value) return fallback;
  // Chemin relatif à la racine uniquement : pas de protocole, pas de `//hote`, pas de `/\hote`.
  if (!value.startsWith('/')) return fallback;
  if (value[1] === '/' || value[1] === '\\') return fallback;
  if (/%2f|%5c/i.test(value)) return fallback;
  if (value.length > 200) return fallback;
  return value;
}
