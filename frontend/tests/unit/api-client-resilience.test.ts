// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { apiClient, setRetrySleepForTests } from '../../src/api/client';
import { ProblemDetailsError } from '../../src/api/problem-details';
import { MAX_RETRY_AFTER_MS, retryDelayMs } from '../../src/api/resilience';
import { classifyPurchaseError } from '../../src/lib/purchase-failure';

const KEY = '11111111-1111-4111-8111-111111111111';

const problem = (status: number, code: string, extra: { title?: string; headers?: Record<string, string> } = {}) =>
  new Response(JSON.stringify({ status, code, title: extra.title ?? code }), {
    status,
    headers: { 'content-type': 'application/problem+json', ...(extra.headers ?? {}) },
  });
const ok = () => new Response(JSON.stringify({ ok: true }), { status: 201, headers: { 'content-type': 'application/json' } });

const headerOf = (fetchMock: ReturnType<typeof vi.fn>, call: number, name: string) =>
  (fetchMock.mock.calls[call][1].headers as Headers).get(name);

describe('apiClient: correlation, traceparent and automatic retries', () => {
  const fetchMock = vi.fn();
  const delays: number[] = [];

  beforeEach(() => {
    fetchMock.mockReset();
    delays.length = 0;
    vi.stubGlobal('fetch', fetchMock);
    vi.stubEnv('VITE_SEND_TRACEPARENT', 'true');
    setRetrySleepForTests(async (ms) => {
      delays.push(ms);
    });
  });
  afterEach(() => {
    vi.unstubAllGlobals();
    vi.unstubAllEnvs();
    setRetrySleepForTests(null);
  });

  it('sends X-Correlation-Id and a W3C traceparent on every request', async () => {
    fetchMock.mockResolvedValueOnce(ok());
    await apiClient('x', { skipAuth: true });
    expect(headerOf(fetchMock, 0, 'X-Correlation-Id')).toMatch(/^[0-9a-f-]{36}$/);
    expect(headerOf(fetchMock, 0, 'traceparent')).toMatch(/^00-[0-9a-f]{32}-[0-9a-f]{16}-01$/);
  });

  it('does not send traceparent cross-origin unless the build opts in', async () => {
    vi.stubEnv('VITE_SEND_TRACEPARENT', '');
    fetchMock.mockResolvedValueOnce(ok());
    await apiClient('https://api.example.test/x', { skipAuth: true });
    expect(headerOf(fetchMock, 0, 'traceparent')).toBeNull();
    expect(headerOf(fetchMock, 0, 'X-Correlation-Id')).not.toBeNull();
  });

  it('503 then success: retries with the same key, correlation id and trace id', async () => {
    fetchMock.mockResolvedValueOnce(problem(503, 'SERVICE_UNAVAILABLE')).mockResolvedValueOnce(ok());
    const attempts: number[] = [];
    const res = await apiClient<{ ok: boolean }>('compra', { method: 'POST', body: '{}', idempotencyKey: KEY, skipAuth: true, onRetry: (n) => attempts.push(n) });
    expect(res.ok).toBe(true);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(headerOf(fetchMock, 1, 'Idempotency-Key')).toBe(KEY);
    expect(headerOf(fetchMock, 1, 'X-Correlation-Id')).toBe(headerOf(fetchMock, 0, 'X-Correlation-Id'));
    const [t1, t2] = [0, 1].map((i) => headerOf(fetchMock, i, 'traceparent')!.split('-'));
    expect(t2[1]).toBe(t1[1]);
    expect(t2[2]).not.toBe(t1[2]);
    expect(delays).toHaveLength(1);
    expect(delays[0]).toBeGreaterThanOrEqual(200);
    expect(delays[0]).toBeLessThanOrEqual(400);
    expect(attempts).toEqual([2]);
  });

  it('gives up after 2 retries with the last error', async () => {
    fetchMock.mockImplementation(async () => problem(502, 'BAD_GATEWAY'));
    await expect(apiClient('compra', { method: 'POST', idempotencyKey: KEY, skipAuth: true })).rejects.toMatchObject({ status: 502 });
    expect(fetchMock).toHaveBeenCalledTimes(3);
  });

  it.each([
    [402, 'PAYMENT_DECLINED'],
    [422, 'VALIDATION_FAILED'],
    [409, 'SEAT_TAKEN'],
    [409, 'CONFLICT'],
    [500, 'INTERNAL_ERROR'],
  ])('%i %s is not retried', async (status, code) => {
    fetchMock.mockImplementation(async () => problem(status, code));
    await expect(apiClient('compra', { method: 'POST', idempotencyKey: KEY, skipAuth: true })).rejects.toBeInstanceOf(ProblemDetailsError);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('a POST without Idempotency-Key is not retried', async () => {
    fetchMock.mockImplementation(async () => problem(503, 'SERVICE_UNAVAILABLE'));
    await expect(apiClient('x', { method: 'POST', skipAuth: true })).rejects.toBeInstanceOf(ProblemDetailsError);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it('a GET is retried after a network error', async () => {
    fetchMock.mockRejectedValueOnce(new TypeError('Failed to fetch')).mockRejectedValueOnce(new TypeError('Failed to fetch')).mockResolvedValueOnce(ok());
    await expect(apiClient('x', { skipAuth: true })).resolves.toEqual({ ok: true });
    expect(fetchMock).toHaveBeenCalledTimes(3);
  });

  it('429 honours Retry-After, capped', async () => {
    fetchMock
      .mockResolvedValueOnce(problem(429, 'RATE_LIMIT_EXCEEDED', { headers: { 'retry-after': '2' } }))
      .mockResolvedValueOnce(problem(429, 'RATE_LIMIT_EXCEEDED', { headers: { 'retry-after': '120' } }))
      .mockResolvedValueOnce(ok());
    await apiClient('x', { skipAuth: true });
    expect(delays).toEqual([2000, MAX_RETRY_AFTER_MS]);
  });

  it('409 "Request already in progress" is retried with the same key', async () => {
    fetchMock.mockResolvedValueOnce(problem(409, 'CONFLICT', { title: 'Request already in progress' })).mockResolvedValueOnce(ok());
    await apiClient('compra', { method: 'POST', idempotencyKey: KEY, skipAuth: true });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(headerOf(fetchMock, 1, 'Idempotency-Key')).toBe(KEY);
  });

  it('retryDelayMs grows exponentially with jitter', () => {
    expect(retryDelayMs(1, null, () => 1)).toBe(400);
    expect(retryDelayMs(2, null, () => 0)).toBe(400);
    expect(retryDelayMs(2, null, () => 1)).toBe(800);
  });

  it('classifies purchase failures', () => {
    const err = (status: number, code: string, title?: string) => new ProblemDetailsError({ status, code, title });
    expect(classifyPurchaseError(err(401, 'UNAUTHORIZED'))).toBe('session');
    expect(classifyPurchaseError(err(503, 'SERVICE_UNAVAILABLE'))).toBe('transient');
    expect(classifyPurchaseError(err(409, 'CONFLICT', 'Request already in progress'))).toBe('transient');
    expect(classifyPurchaseError(new TypeError('x'))).toBe('transient');
    expect(classifyPurchaseError(err(402, 'PAYMENT_DECLINED'))).toBe('permanent');
    expect(classifyPurchaseError(err(502, 'ISSUANCE_FAILED_COMPENSATED'))).toBe('permanent');
    expect(classifyPurchaseError(err(409, 'PRICE_CHANGED'))).toBe('permanent');
  });
});
