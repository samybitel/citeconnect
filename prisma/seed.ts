/* eslint-disable no-console */
import { db } from './seed/db';
import { seedCatalog } from './seed/catalog';
import { seedDemoUser } from './seed/demoUser';
import { seedTestUser } from './seed/testUser';

async function main() {
  console.log('Seed du catalogue…');
  await seedCatalog();
  console.log('Seed des données de démonstration…');
  await seedDemoUser();
  console.log('Seed du compte de test…');
  await seedTestUser();
  console.log('Terminé.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await db.$disconnect();
  });
