import type { HelmetOptions } from 'helmet';

/**
 * Security headers (helmet). The CSP is off on purpose: Swagger UI (/api/docs, /api/docs-v2) loads inline scripts and styles
 * and this process serves JSON, not pages. `Cross-Origin-Resource-Policy: cross-origin` lets the frontend (another origin on
 * Netlify) read the API answers through CORS; the default `same-origin` would block them. COEP is off for the same reason.
 */
export function helmetOptions(): HelmetOptions {
  return {
    contentSecurityPolicy: false,
    crossOriginResourcePolicy: { policy: 'cross-origin' },
    crossOriginEmbedderPolicy: false,
  };
}

/** `/api/docs` (the generated Swagger of the whole system) is not public in production unless SWAGGER_PUBLIC=true. `/api/docs-v2` always is. */
export function swaggerPublico(env: NodeJS.ProcessEnv = process.env): boolean {
  return env.NODE_ENV !== 'production' || env.SWAGGER_PUBLIC === 'true';
}
