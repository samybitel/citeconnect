import type { NextRequest } from 'next/server';
import bcrypt from 'bcryptjs';
import { prisma } from '@/lib/db';
import { createSession, verifyPassword } from '@/lib/auth';
import { audit, getClientIp, isSameOrigin, isThrottled, rateLimit } from '@/lib/security';
import { loginSchema } from '@/lib/validation';
import { ApiError, ok, parseBody, route, validate } from '@/lib/api';

const IP_WINDOW = 15 * 60 * 1000;
const ACCT_WINDOW = 30 * 60 * 1000;

// Un seul hash calculé au premier besoin : il sert à payer le même coût bcrypt quand
// l'adresse n'existe pas, sinon le temps de réponse indique quels comptes existent.
let dummyHash: Promise<string> | null = null;
function dummyPasswordHash() {
  dummyHash ??= bcrypt.hash(`${Date.now()}-${Math.random()}`, 12);
  return dummyHash;
}

export async function POST(req: NextRequest) {
  return route(async () => {
    if (!isSameOrigin(req)) throw new ApiError(403, 'Origine de requête invalide.');
    const ip = getClientIp(req);
    const ipKey = `login:ip:${ip}`;
    if (!rateLimit(ipKey, 30, IP_WINDOW)) {
      throw new ApiError(429, 'Trop de tentatives depuis cette adresse. Réessayez dans quelques minutes.');
    }

    const input = validate(loginSchema, await parseBody(req));
    const email = input.email.toLowerCase();
    const acctKey = `login:acct:${email}`;
    if (isThrottled(acctKey, 8, ACCT_WINDOW)) {
      await audit({ action: 'LOGIN_LOCKED', entity: 'Auth', ip, metadata: { email } });
      throw new ApiError(429, 'Trop de tentatives échouées pour ce compte. Réessayez plus tard.');
    }

    const user = await prisma.user.findUnique({ where: { email } });
    const passwordOk = await verifyPassword(input.password, user?.passwordHash ?? (await dummyPasswordHash()));

    if (!user || !passwordOk) {
      rateLimit(acctKey, 8, ACCT_WINDOW);
      await audit({ action: 'LOGIN_FAILED', entity: 'Auth', ip, metadata: { email } });
      throw new ApiError(401, 'Adresse électronique ou mot de passe incorrect.');
    }

    await createSession(user.id, { ip, userAgent: req.headers.get('user-agent') });
    await audit({ userId: user.id, action: 'LOGIN', entity: 'Auth', ip, userAgent: req.headers.get('user-agent') });

    return ok({
      user: { id: user.id, firstName: user.firstName, lastName: user.lastName, email: user.email, username: user.username },
    });
  });
}
