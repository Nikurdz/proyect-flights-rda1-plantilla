import { getStoredToken } from '../lib/storage';
import { endSession } from '../lib/auth-actions';
import { ProblemDetailsError, type ProblemDetailsPayload } from './problem-details';
import {
  MAX_AUTO_RETRIES,
  newCorrelationId,
  newSpanId,
  newTraceId,
  parseRetryAfter,
  retryDelayMs,
  shouldRetry,
  shouldSendTraceparent,
  traceparentOf,
} from './resilience';

// Resolves base API URL. In Vite dev mode with proxy, default to /api/v1 to bypass CORS.
export const API_BASE_URL: string = import.meta.env.VITE_API_URL || (import.meta.env.DEV ? '/api/v1' : 'https://proyect-flights-rda1-plantilla.onrender.com/api/v1');

export interface RequestOptions extends RequestInit {
  idempotencyKey?: string;
  skipAuth?: boolean;
  /** A 401 does not end the session (the purchase screen explains it and offers to recover the order). */
  keepSessionOn401?: boolean;
  /** Called with the attempt number that is about to start (2 = first automatic retry). */
  onRetry?: (attempt: number) => void;
}

let sleep: (ms: number) => Promise<void> = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
/** Tests replace the real wait. */
export function setRetrySleepForTests(fn: ((ms: number) => Promise<void>) | null): void {
  sleep = fn ?? ((ms) => new Promise((resolve) => setTimeout(resolve, ms)));
}

// Global server wake-up listener subscribers
type WakeUpListener = (status: { isWakingUp: boolean; elapsedSeconds: number }) => void;
const wakeUpListeners: Set<WakeUpListener> = new Set();

export function onServerWakeUpChange(listener: WakeUpListener): () => void {
  wakeUpListeners.add(listener);
  return () => wakeUpListeners.delete(listener);
}

function notifyWakeUp(status: { isWakingUp: boolean; elapsedSeconds: number }) {
  wakeUpListeners.forEach((fn) => fn(status));
}

/**
 * Authenticated download (CSV and similar): same token, same error handling as `apiClient`, but the body is
 * returned as a Blob. An error answer is still `application/problem+json`.
 */
export async function apiBlob(endpoint: string, accept = 'text/csv'): Promise<Blob> {
  const url = endpoint.startsWith('http') ? endpoint : `${API_BASE_URL.replace(/\/$/, '')}/${endpoint.replace(/^\//, '')}`;
  const headers = new Headers({ Accept: `${accept}, application/problem+json` });
  const token = getStoredToken();
  if (token) headers.set('Authorization', `Bearer ${token}`);
  headers.set('X-Correlation-Id', newCorrelationId());
  if (shouldSendTraceparent(url)) headers.set('traceparent', traceparentOf(newTraceId(), newSpanId()));

  let response: Response;
  try {
    response = await fetch(url, { headers });
  } catch {
    throw new ProblemDetailsError({ status: 503, code: 'SERVICE_UNAVAILABLE' });
  }
  if (!response.ok) {
    let errorPayload: ProblemDetailsPayload = {};
    const contentType = response.headers.get('content-type') || '';
    if (contentType.includes('json')) {
      try {
        errorPayload = await response.json();
      } catch {
        errorPayload = {};
      }
    }
    errorPayload.status = response.status;
    if (response.status === 401) endSession();
    throw new ProblemDetailsError(errorPayload, response.headers.get('x-correlation-id') || undefined);
  }
  return response.blob();
}

/** Saves a Blob as a file through a temporary object URL. */
export function saveBlob(blob: Blob, filename: string): void {
  const href = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = href;
  link.download = filename;
  document.body.appendChild(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(href), 1000);
}

export async function apiClient<T>(endpoint: string, options: RequestOptions = {}): Promise<T> {
  const url = endpoint.startsWith('http') ? endpoint : `${API_BASE_URL.replace(/\/$/, '')}/${endpoint.replace(/^\//, '')}`;

  const headers = new Headers(options.headers || {});
  headers.set('Accept', 'application/json');

  if (options.body && !(options.body instanceof FormData) && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }

  if (!options.skipAuth) {
    const token = getStoredToken();
    if (token && !headers.has('Authorization')) {
      headers.set('Authorization', `Bearer ${token}`);
    }
  }

  if (options.idempotencyKey) {
    headers.set('Idempotency-Key', options.idempotencyKey);
  }

  // Wake-up monitoring timer (Render cold start detection)
  let wakeTimer: ReturnType<typeof setTimeout> | null = null;
  let intervalTimer: ReturnType<typeof setInterval> | null = null;
  let elapsed = 0;
  let isWaking = false;

  wakeTimer = setTimeout(() => {
    isWaking = true;
    elapsed = 5;
    notifyWakeUp({ isWakingUp: true, elapsedSeconds: elapsed });

    intervalTimer = setInterval(() => {
      elapsed += 1;
      notifyWakeUp({ isWakingUp: true, elapsedSeconds: elapsed });
    }, 1000);
  }, 4000);

  // One logical request = one correlation id and one trace id, kept across its automatic retries.
  const correlationHeader = newCorrelationId();
  const traceId = newTraceId();
  const sendTrace = shouldSendTraceparent(url);
  const hasKey = Boolean(options.idempotencyKey);
  const method = (options.method || 'GET').toUpperCase();
  const { idempotencyKey: _k, skipAuth: _s, keepSessionOn401, onRetry, ...fetchOptions } = options;
  void _k;
  void _s;

  try {
    let retries = 0;
    let response: Response;
    let correlationId: string | undefined;
    let errorPayload: ProblemDetailsPayload = {};
    for (;;) {
      // A fresh Headers per attempt: same correlation id and trace id, new span id.
      const attemptHeaders = new Headers(headers);
      attemptHeaders.set('X-Correlation-Id', correlationHeader);
      if (sendTrace) attemptHeaders.set('traceparent', traceparentOf(traceId, newSpanId()));

      let failure: { status?: number; retryAfter?: number | null } | null = null;
      try {
        response = await fetch(url, { ...fetchOptions, headers: attemptHeaders });
      } catch (networkError) {
        if (options.signal?.aborted) throw networkError;
        response = undefined as unknown as Response;
        failure = {};
      }

      if (!failure) {
        correlationId = response.headers.get('x-correlation-id') || undefined;
        if (response.ok) break;
        errorPayload = {};
        const contentType = response.headers.get('content-type') || '';
        if (contentType.includes('application/problem+json') || contentType.includes('application/json')) {
          try {
            errorPayload = await response.json();
          } catch {
            errorPayload = {};
          }
        }
        // Anything else (an HTML error page from a proxy, plain text) is dropped on purpose: it is
        // not for people, and the status alone says what happened.
        failure = { status: response.status, retryAfter: parseRetryAfter(response.headers.get('retry-after')) };
      }

      if (
        retries < MAX_AUTO_RETRIES &&
        shouldRetry({ method, hasIdempotencyKey: hasKey, status: failure.status, code: errorPayload.code, title: errorPayload.title })
      ) {
        retries += 1;
        await sleep(retryDelayMs(retries, failure.retryAfter));
        onRetry?.(retries + 1);
        continue;
      }
      if (failure.status == null) throw new ProblemDetailsError({ status: 503, code: 'SERVICE_UNAVAILABLE' });
      break;
    }

    if (wakeTimer) clearTimeout(wakeTimer);
    if (intervalTimer) clearInterval(intervalTimer);
    if (isWaking) {
      notifyWakeUp({ isWakingUp: false, elapsedSeconds: 0 });
    }

    if (!response.ok) {
      errorPayload.status = response.status;

      // The token the server rejected is useless: forget it (and what it fetched) so the app can
      // fall back to a guest session or the login page instead of repeating the failure.
      if (response.status === 401 && !options.skipAuth && !keepSessionOn401) {
        endSession();
      }
      throw new ProblemDetailsError(errorPayload, correlationId);
    }

    if (response.status === 204) {
      return {} as T;
    }

    return (await response.json()) as T;
  } catch (error) {
    if (wakeTimer) clearTimeout(wakeTimer);
    if (intervalTimer) clearInterval(intervalTimer);
    if (isWaking) {
      notifyWakeUp({ isWakingUp: false, elapsedSeconds: 0 });
    }

    if (error instanceof ProblemDetailsError) {
      throw error;
    }

    // Network error or fetch failed
    throw new ProblemDetailsError({ status: 503, code: 'SERVICE_UNAVAILABLE' });
  }
}
