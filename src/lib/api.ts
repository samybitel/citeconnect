import { NextResponse } from 'next/server';
import { ZodError, type ZodTypeAny, type infer as Infer } from 'zod';

export class ApiError extends Error {
  status: number;
  issues?: Record<string, string>;
  constructor(status: number, message: string, issues?: Record<string, string>) {
    super(message);
    this.status = status;
    this.issues = issues;
  }
}

export function ok<T>(data: T, status = 200) {
  return NextResponse.json(data, { status });
}

export function fail(message: string, status = 400, issues?: Record<string, string>) {
  return NextResponse.json({ error: message, issues }, { status });
}

export const unauthorized = () => fail('Authentification requise.', 401);
export const forbidden = () => fail('Accès refusé.', 403);
export const notFound = () => fail('Ressource introuvable.', 404);

export async function parseBody(req: Request): Promise<unknown> {
  try {
    return await req.json();
  } catch {
    throw new ApiError(400, 'Corps de requête invalide.');
  }
}

/** Un Content-Type autre que multipart est une erreur client, pas un plantage. */
export async function parseForm(req: Request): Promise<FormData> {
  try {
    return await req.formData();
  } catch {
    throw new ApiError(400, 'Formulaire de dépôt invalide.');
  }
}

export function validate<S extends ZodTypeAny>(schema: S, data: unknown): Infer<S> {
  const result = schema.safeParse(data);
  if (!result.success) {
    const issues: Record<string, string> = {};
    for (const issue of result.error.issues) {
      const key = issue.path.join('.') || '_';
      if (!issues[key]) issues[key] = issue.message;
    }
    throw new ApiError(400, result.error.issues[0]?.message ?? 'Données invalides.', issues);
  }
  return result.data;
}

type Handler = () => Promise<Response>;

/**
 * En-têtes de toutes les réponses API. Ils ne viennent plus de next.config :
 * la route qui renvoie un document doit pouvoir être encadrée par notre propre page
 * (aperçu PDF), ce que le `frame-ancestors 'none'` global interdisait.
 * Une route peut poser sa valeur : on n'écrase jamais un en-tête déjà présent.
 */
const API_HEADERS: Record<string, string> = {
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'X-Frame-Options': 'DENY',
  'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'; base-uri 'none'",
  'Cross-Origin-Resource-Policy': 'same-origin',
  'Cache-Control': 'no-store',
};

function applyApiHeaders(res: Response) {
  for (const [key, value] of Object.entries(API_HEADERS)) {
    if (!res.headers.has(key)) res.headers.set(key, value);
  }
  return res;
}

/** Enveloppe les routes API : en-têtes de sécurité et erreurs normalisées. */
export async function route(handler: Handler): Promise<Response> {
  try {
    return applyApiHeaders(await handler());
  } catch (e) {
    if (e instanceof ApiError) return applyApiHeaders(fail(e.message, e.status, e.issues));
    if (e instanceof ZodError) return applyApiHeaders(fail(e.issues[0]?.message ?? 'Données invalides.', 400));
    // Rien de l'erreur n'est renvoyé au client ni écrit tel quel : une trace Prisma
    // peut contenir la requête SQL et les valeurs recherchées.
    const name = e instanceof Error ? e.constructor.name : 'Erreur';
    const code = (e as { code?: string } | null)?.code ?? '';
    console.error(`[API] erreur interne (${name}${code ? ` ${code}` : ''})`);
    return applyApiHeaders(fail('Une erreur interne est survenue.', 500));
  }
}