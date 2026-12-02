import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import pg from 'pg';
import { resolvePgPoolConfig } from '../../src/lib/database-url';

export const db = new PrismaClient({ adapter: new PrismaPg(new pg.Pool(resolvePgPoolConfig())) });

export async function removeAccount(email: string) {
  const existing = await db.user.findUnique({ where: { email } });
  if (existing) {
    await db.user.delete({ where: { id: existing.id } });
  }
}
