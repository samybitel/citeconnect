/* eslint-disable no-console */
import { DEMO_ACCOUNT } from '../../src/lib/constants';
import { demoLogin } from '../../src/lib/demo';
import { demoDates } from '../data/demoUser';
import { seedDemoActivity } from './demoActivity';
import { seedDemoDocuments, seedDemoIdentity } from './demoAccount';
import { removeAccount } from './db';

export async function seedDemoUser() {
  const demo = demoLogin();
  if (!demo) {
    console.log('DEMO_PASSWORD non défini : le compte de démonstration n’est pas créé.');
    return;
  }
  await removeAccount(DEMO_ACCOUNT.email);
  const userId = await seedDemoIdentity(demo.password);
  await seedDemoDocuments(userId);
  await seedDemoActivity(userId, demoDates(new Date()));

  // Le mot de passe n'est jamais écrit dans les journaux : il n'existe que dans
  // la variable d'environnement qui a lancé le seed.
  console.log(`Compte de démonstration prêt : ${demo.email}`);
}
