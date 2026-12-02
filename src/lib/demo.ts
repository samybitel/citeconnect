// Pas de `server-only` ici : prisma/seed.ts l'importe aussi, et ce module est exécuté hors
// de Next. Il ne lit que l'environnement, donc l'appeler depuis un composant client ne
// renverrait rien à exploiter (process.env y est vide).
import { autoSeed } from './autoseed';
import { DEMO_ACCOUNT, TEST_ACCOUNT } from './constants';

export type DemoLogin = { email: string; password: string };

/**
 * Comptes de démonstration. Le mot de passe vient uniquement de l'environnement
 * (DEMO_PASSWORD / TEST_PASSWORD) : le dépôt ne contient aucun identifiant utilisable,
 * et un compte dont le mot de passe n'est pas défini n'est ni créé ni affiché.
 */
export function demoLogin(): DemoLogin | null {
  const password = process.env.DEMO_PASSWORD;
  return password ? { email: DEMO_ACCOUNT.email, password } : null;
}

export function testLogin(): DemoLogin | null {
  const password = process.env.TEST_PASSWORD;
  return password ? { email: TEST_ACCOUNT.email, password } : null;
}

/**
 * L'adresse du compte de démonstration, et elle seule, est destinée au navigateur.
 * Le mot de passe ne quitte jamais le serveur : affiché dans une page publique, il serait
 * lisible dans le HTML et dans le payload RSC par n'importe quel visiteur. `demoLogin()`
 * reste réservé au seed et aux routes serveur.
 */
export function demoEmail(): string | null {
  if (!process.env.DEMO_PASSWORD) return null;
  // La page de connexion est très souvent la première requête du site : c'est ici que la
  // préparation doit démarrer, avant qu'une route serveur n'ait touché la base.
  autoSeed();
  return DEMO_ACCOUNT.email;
}
