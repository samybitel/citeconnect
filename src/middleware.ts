import { NextResponse, type NextRequest } from 'next/server';
import { safeNext } from '@/lib/redirect';

const COOKIE_NAME = process.env.SESSION_COOKIE_NAME ?? 'cc_session';
const PROTECTED = ['/dashboard', '/account', '/services', '/transport', '/notifications'];
const IS_DEV = process.env.NODE_ENV !== 'production';

/**
 * En-têtes de durcissement posés sur toutes les pages.
 * La CSP utilise un nonce renouvelé à chaque requête : plus besoin de 'unsafe-inline',
 * donc une injection HTML ne peut plus exécuter de script. Next.js lit l'en-tête et
 * ajoute le nonce à ses propres scripts ; le script du thème le reçoit explicitement.
 */
function buildCsp(nonce: string) {
  const directives = [
    "default-src 'self'",
    [
      "script-src 'self'",
      `'nonce-${nonce}'`,
      IS_DEV && "'unsafe-eval'",
      IS_DEV && 'ws:',
    ]
      .filter(Boolean)
      .join(' '),
    // 'unsafe-inline' reste nécessaire pour style-src : les navigateurs n'appliquent pas
    // les nonces aux attributs style="..." (couleurs dynamiques des lignes de transport).
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data: blob:",
    "font-src 'self' data:",
    `connect-src 'self'${IS_DEV ? ' ws: wss:' : ''}`,
    "form-action 'self'",
    "frame-ancestors 'none'",
    // 'self' : l'aperçu d'un document (PDF) est encadré par notre propre page.
    "frame-src 'self'",
    "object-src 'none'",
    "base-uri 'self'",
  ];
  return directives.join('; ');
}

const HARDENING: Record<string, string> = {
  'X-Frame-Options': 'DENY',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'X-DNS-Prefetch-Control': 'off',
  'X-Permitted-Cross-Domain-Policies': 'none',
  'Cross-Origin-Opener-Policy': 'same-origin',
  'Cross-Origin-Resource-Policy': 'same-origin',
  'Permissions-Policy': 'camera=(), microphone=(), geolocation=(), payment=(), usb=(), magnetometer=(), gyroscope=(), accelerometer=(), interest-cohort=()',
};

export function middleware(req: NextRequest) {
  const { pathname } = req.nextUrl;
  const nonce = self.btoa(self.crypto.randomUUID());

  const csp = buildCsp(nonce);

  const headers = new Headers(req.headers);
  headers.set('x-nonce', nonce);
  // Next va chercher le nonce de SES scripts inline (la charge RSC) dans l'en-tête CSP
  // de la requête, jamais dans celui de la réponse. Sans cette copie, ses <script>
  // partent sans nonce, la CSP les bloque et la page reste blanche.
  headers.set('content-security-policy', csp);

  const res = NextResponse.next({ request: { headers } });
  res.headers.set('Content-Security-Policy', csp);
  for (const [key, value] of Object.entries(HARDENING)) res.headers.set(key, value);
  // En HTTPS seulement (Wasmer termine le TLS) : un HSTS envoyé sur HTTP est ignoré.
  res.headers.set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains; preload');

  if (PROTECTED.some((p) => pathname.startsWith(p)) && !req.cookies.get(COOKIE_NAME)?.value) {
    const url = new URL('/login', req.url);
    url.searchParams.set('next', safeNext(pathname + req.nextUrl.search, pathname));
    return NextResponse.redirect(url);
  }

  return res;
}

export const config = {
  matcher: '/((?!api|_next/static|_next/image|favicon.ico|robots.txt).*)',
};
