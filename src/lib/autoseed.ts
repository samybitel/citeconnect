/* eslint-disable no-console */
import { DEMO_ACCOUNT, TEST_ACCOUNT } from './constants';

/**
 * Certains hébergeurs (Wasmer Edge, la plupart des paquets `deploy/`) ne donnent aucun shell :
 * impossible d'y lancer `tsx prisma/seed.ts`. Le site prépare donc lui-même ce qui doit
 * exister avant la première visite, une seule fois par processus.
 *
 * Règles : jamais destructif (le seed de démo ne tourne que si le compte est absent), jamais
 * bloquant (les requêtes en cours ne l'attendent pas), jamais silencieux en cas d'échec. Tout
 * ce qui ouvre une connexion est importé dans `run()` : appeler `autoSeed()` doit rester gratuit.
 */

let started: Promise<void> | null = null;

export function autoSeed(): void {
  // `next build` importe les modules des pages : sans ce garde-fou, il tenterait de se
  // connecter à une base qui n'existe pas encore au moment de la compilation.
  if (process.env.NEXT_PHASE === 'phase-production-build') return;
  if (started) return;
  started = run().catch((error: unknown) => {
    const message = error instanceof Error ? error.message : String(error);
    console.error(`[CiteConnect] préparation automatique impossible : ${message}`);
  });
}

async function run() {
  const [{ db }, { seedCatalog }, { seedDemoUser }, { seedTestUser }] = await Promise.all([
    import('../../prisma/seed/db'),
    import('../../prisma/seed/catalog'),
    import('../../prisma/seed/demoUser'),
    import('../../prisma/seed/testUser'),
  ]);

  // Le catalogue (démarches, forfaits, billets) est des données de référence : il manque sur
  // toute base neuve, que la démonstration soit activée ou non.
  if ((await db.procedure.count()) === 0) {
    await seedCatalog();
    console.log('[CiteConnect] catalogue installé.');
  }

  if (process.env.DEMO_MODE !== 'true') return;
  if (!process.env.DEMO_PASSWORD) {
    console.log(
      '[CiteConnect] DEMO_MODE=true mais DEMO_PASSWORD vide : aucun compte de démonstration. ' +
        'Déclare cette variable (fichier .env, ou dashboard de l’hébergeur) puis redémarre.',
    );
    return;
  }

  if (!(await db.user.findUnique({ where: { email: DEMO_ACCOUNT.email }, select: { id: true } }))) {
    await seedDemoUser();
  }
  if (
    process.env.TEST_PASSWORD &&
    !(await db.user.findUnique({ where: { email: TEST_ACCOUNT.email }, select: { id: true } }))
  ) {
    await seedTestUser();
  }
}
