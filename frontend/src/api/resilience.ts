import { generateUUID } from '../lib/uuid';

/** Automatic retries after the first attempt. */
export const MAX_AUTO_RETRIES = 2;
/** Upper bound for a server-requested `Retry-After`, in milliseconds. */
export const MAX_RETRY_AFTER_MS = 5000;

function randomHex(bytes: number): string {
  for (;;) {
    const buffer = new Uint8Array(bytes);
    if (typeof crypto !== 'undefined' && crypto.getRandomValues) crypto.getRandomValues(buffer);
    else for (let i = 0; i < bytes; i += 1) buffer[i] = Math.floor(Math.random() * 256);
    const hex = Array.from(buffer, (b) => b.toString(16).padStart(2, '0')).join('');
    // W3C: an all-zero identifier is invalid.
    if (/[1-9a-f]/.test(hex)) return hex;
  }
}

/** W3C trace id (32 hex): the same for every retry of one logical request. */
export const newTraceId = (): string => randomHex(16);
/** W3C span id (16 hex): a new one per attempt. */
export const newSpanId = (): string => randomHex(8);
export const traceparentOf = (traceId: string, spanId: string): string => `00-${traceId}-${spanId}-01`;
export const newCorrelationId = (): string => generateUUID();

/**
 * `traceparent` on every request. In a browser the API is another origin and its CORS `allowedHeaders`
 * must list `traceparent` first: until then it is only sent through the same-origin dev proxy, or when
 * the build opts in with `VITE_SEND_TRACEPARENT=true`.
 */
export function shouldSendTraceparent(requestUrl: string): boolean {
  return import.meta.env.VITE_SEND_TRACEPARENT === 'true' || requestUrl.startsWith('/');
}

/** Wait before retry number `retry` (1 = first): exponential with jitter, or the capped `Retry-After`. */
export function retryDelayMs(retry: number, retryAfterMs?: number | null, random: () => number = Math.random): number {
  if (retryAfterMs != null) return Math.min(retryAfterMs, MAX_RETRY_AFTER_MS);
  return Math.round(400 * 2 ** (retry - 1) * (0.5 + random() * 0.5));
}

/** `Retry-After` in seconds (the HTTP-date form is ignored). */
export function parseRetryAfter(value: string | null | undefined): number | null {
  const seconds = Number((value ?? '').trim());
  return value && Number.isFinite(seconds) && seconds >= 0 ? seconds * 1000 : null;
}

/** 409 of the idempotency layer: the same key is still being processed. */
export function isRequestInProgress(status: number, code?: string, title?: string): boolean {
  return status === 409 && code === 'CONFLICT' && (title ?? '').toLowerCase() === 'request already in progress';
}

/**
 * Whether a failure deserves another try. Only GET/HEAD or a call with an Idempotency-Key (the SAME key
 * is reused) is safe, and only for transient failures: no answer, 502/503/504, 429 or "request in
 * progress". Business errors (402, 422, 409 SEAT_TAKEN, `…_COMPENSATED` outcomes) are never retried.
 */
export function shouldRetry(args: { method: string; hasIdempotencyKey: boolean; status?: number; code?: string; title?: string }): boolean {
  const method = args.method.toUpperCase();
  if (!(method === 'GET' || method === 'HEAD' || args.hasIdempotencyKey)) return false;
  if (args.status == null) return true; // network error or timeout
  if (args.code?.endsWith('_COMPENSATED')) return false;
  return [502, 503, 504, 429].includes(args.status) || isRequestInProgress(args.status, args.code, args.title);
}
