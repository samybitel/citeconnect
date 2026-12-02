import type { Prisma } from '@prisma/client';
import { TEST_ACCOUNT } from '../../src/lib/constants';

export const TEST_USER: Omit<Prisma.UserUncheckedCreateInput, 'passwordHash'> = {
  email: TEST_ACCOUNT.email,
  username: TEST_ACCOUNT.username,
  firstName: TEST_ACCOUNT.firstName,
  lastName: TEST_ACCOUNT.lastName,
  birthDate: new Date('1995-03-20T00:00:00'),
  role: 'CITIZEN',
  isDemo: false,
};

export function testWelcomeNotification(userId: string): Prisma.NotificationUncheckedCreateInput {
  return {
    userId,
    type: 'SYSTEM',
    title: 'Bienvenue sur CiteConnect',
    body: 'Votre compte a été créé. Complétez votre profil pour profiter de tous les services.',
    link: '/account',
    read: false,
    isDemo: false,
  };
}
