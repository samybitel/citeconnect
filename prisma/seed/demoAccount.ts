import bcrypt from 'bcryptjs';
import { db } from './db';
import { writeDemoAvatar, writeDemoDoc } from '../helpers';
import { DEMO_AVATAR_INITIALS, DEMO_DOC_FILES, DEMO_USER, demoDocuments } from '../data/demoUser';

export async function seedDemoIdentity(password: string) {
  const passwordHash = await bcrypt.hash(password, 12);
  const user = await db.user.create({ data: { ...DEMO_USER, passwordHash } });
  const avatarPath = await writeDemoAvatar(user.id, DEMO_AVATAR_INITIALS);
  await db.user.update({ where: { id: user.id }, data: { avatarPath } });
  return user.id;
}

// Documents officiels fictifs
export async function seedDemoDocuments(userId: string) {
  const storedNames = await Promise.all(DEMO_DOC_FILES.map((f) => writeDemoDoc(userId, f.name, f.text)));
  await db.document.createMany({ data: demoDocuments(userId, storedNames) });
}
