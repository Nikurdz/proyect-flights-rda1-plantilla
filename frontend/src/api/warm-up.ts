import { API_BASE_URL } from './client';

/**
 * Fire-and-forget `GET /health/live` (it does not touch the database) so a server that scaled to
 * zero starts while the person picks a search. It uses plain `fetch`, not `apiFetch`, so it never
 * counts as a slow request or shows the wake-up banner; every error is ignored.
 */
export function warmUpApi(fetchFn: typeof fetch = fetch): void {
  try {
    void fetchFn(`${API_BASE_URL.replace(/\/$/, '')}/health/live`, { cache: 'no-store' }).catch(() => undefined);
  } catch {
    // A missing fetch or an invalid URL must never break the app.
  }
}
