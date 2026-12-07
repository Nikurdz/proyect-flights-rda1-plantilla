// @vitest-environment jsdom
import React from 'react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, render, screen, waitFor } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';

vi.mock('../../src/api/client', () => ({ apiClient: vi.fn(), apiBlob: vi.fn(), saveBlob: vi.fn() }));

import { apiClient } from '../../src/api/client';
import { SEAT_MAP_REFRESH_MS, useMapaAsientos } from '../../src/api/endpoints/offers';
import { SeatSelector } from '../../src/features/checkout/SeatSelector';

const mocked = vi.mocked(apiClient);
const LEG = 'leg-1';

const mapa = (heldA: boolean) => ({
  trayectoId: LEG,
  numeroVuelo: 'RA100',
  filas: [
    {
      rowNumber: 12,
      seats: [
        { seatNumber: '12A', isAvailable: !heldA, status: heldA ? 'HELD' : 'AVAILABLE', characteristics: [] },
        { seatNumber: '12B', isAvailable: true, status: 'AVAILABLE', characteristics: [] },
      ],
    },
  ],
});

const oferta = { ofertaId: 'of-1', trayectos: [{ itinerarioId: LEG, numeroVuelo: 'RA100', origen: 'UIO', destino: 'GYE' }] } as never;

afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

function wrap(client: QueryClient, ui: React.ReactElement) {
  return <QueryClientProvider client={client}>{ui}</QueryClientProvider>;
}

describe('seat map refresh', () => {
  it('refreshes every 5 seconds, only while the page is in view', async () => {
    mocked.mockResolvedValue(mapa(false));
    const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
    const Probe = () => {
      useMapaAsientos('of-1', LEG);
      return null;
    };
    render(wrap(client, <Probe />));
    await waitFor(() => expect(client.getQueryCache().findAll({ queryKey: ['asientos'] })[0]?.state.data).toBeDefined());
    const observer = client.getQueryCache().findAll({ queryKey: ['asientos'] })[0]?.observers[0];
    expect(SEAT_MAP_REFRESH_MS).toBe(5_000);
    expect(observer?.options.refetchInterval).toBe(5_000);
    expect(observer?.options.refetchIntervalInBackground).toBe(false);
  });

  it('drops a pick that became unavailable and tells the traveller', async () => {
    mocked.mockResolvedValue(mapa(true));
    const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
    const onChange = vi.fn();
    render(wrap(client, <SeatSelector oferta={oferta} passengers={[{ id: 'p1', label: 'Pasajero 1' }]} value={{ p1: { [LEG]: '12A' } }} onChange={onChange} />));
    await waitFor(() => expect(onChange).toHaveBeenCalledWith({}));
    expect((await screen.findByRole('status')).textContent).toContain('El asiento 12A ya no está disponible; elige otro.');
  });
});
