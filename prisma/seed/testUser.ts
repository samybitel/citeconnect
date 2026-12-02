/* eslint-disable no-console */
import bcrypt from 'bcryptjs';
import { TEST_ACCOUNT } from '../../src/lib/constants';
import { testLogin } from '../../src/lib/demo';
import { TEST_USER, testWelcomeNotification } from '../data/testUser';
import { db, removeAccount } from './db';

export async function seedTestUser() {
  const test = testLogin();
  if (!test) {
    console.log('TEST_PASSWORD non défini : le compte de test n’est pas créé.');
    return;
  }
  await removeAccount(TEST_ACCOUNT.email);
  const passwordHash = await bcrypt.hash(test.password, 12);
  const user = await db.user.create({ data: { ...TEST_USER, passwordHash } });
  await db.notification.create({ data: testWelcomeNotification(user.id) });

  console.log(`Compte de test prêt : ${test.email}`);
}
