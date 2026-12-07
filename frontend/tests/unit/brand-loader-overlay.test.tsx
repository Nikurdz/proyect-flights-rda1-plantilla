// @vitest-environment jsdom
import React from 'react';
import { act, cleanup, render, screen } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { BrandLoaderOverlay } from '../../src/components/common/BrandLoaderOverlay';
import { warmUpApi } from '../../src/api/warm-up';

beforeEach(() => {
  vi.useFakeTimers();
});

afterEach(() => {
  cleanup();
  vi.useRealTimers();
});

describe('BrandLoaderOverlay', () => {
  it('is a polite status region and starts with the first message', () => {
    render(<BrandLoaderOverlay />);
    const status = screen.getByRole('status');
    expect(status.getAttribute('aria-live')).toBe('polite');
    expect(screen.getByText('Preparando tu reserva…')).toBeTruthy();
  });

  it('changes the message and warns that the server is waking up after 4 seconds', () => {
    render(<BrandLoaderOverlay />);
    act(() => {
      vi.advanceTimersByTime(1600);
    });
    expect(screen.getByText('Apartando tus asientos…')).toBeTruthy();
    expect(screen.queryByText('Preparando tu reserva…')).toBeNull();
    act(() => {
      vi.advanceTimersByTime(2500);
    });
    expect(screen.getByText('Despertando el servidor, puede tardar unos segundos…')).toBeTruthy();
  });
});

describe('warmUpApi', () => {
  it('pings /health/live without caching and ignores failures', async () => {
    const fetchFn = vi.fn().mockRejectedValue(new Error('offline'));
    warmUpApi(fetchFn as unknown as typeof fetch);
    expect(fetchFn).toHaveBeenCalledTimes(1);
    const [url, init] = fetchFn.mock.calls[0];
    expect(String(url)).toMatch(/\/health\/live$/);
    expect(init).toMatchObject({ cache: 'no-store' });
    await Promise.resolve();
  });
});
