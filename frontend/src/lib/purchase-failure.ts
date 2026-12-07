import { isRequestInProgress } from '../api/resilience';
import { ProblemDetailsError } from '../api/problem-details';

/**
 * How a failed purchase ended, to decide what to show and which Idempotency-Key to use:
 * - `session`: 401, the token expired; the purchase may have gone through.
 * - `transient`: network, 5xx, 429 or "request in progress" after the retries; the payment may still be
 *   processing and retrying reuses the same key.
 * - `permanent`: a business rejection (402, fraud, price changed, seats…): a new attempt.
 */
export type PurchaseFailure = 'session' | 'transient' | 'permanent';

export function classifyPurchaseError(error: unknown): PurchaseFailure {
  if (!(error instanceof ProblemDetailsError)) return 'transient';
  if (error.status === 401) return 'session';
  // A stored business outcome wins even when it comes with a 5xx status.
  if (error.code === 'ISSUANCE_FAILED_COMPENSATED' || error.status === 402) return 'permanent';
  if (isRequestInProgress(error.status, error.code, error.title) || error.status === 429 || error.status >= 500) return 'transient';
  return 'permanent';
}
