import { timingSafeEqual } from 'node:crypto';

/** Constant-time comparison of the presented scrape token with the configured one (different lengths never reach timingSafeEqual). */
export function tokenMetricasValido(presentado: string, esperado: string): boolean {
  const a = Buffer.from(presentado);
  const b = Buffer.from(esperado);
  return a.length === b.length && timingSafeEqual(a, b);
}
