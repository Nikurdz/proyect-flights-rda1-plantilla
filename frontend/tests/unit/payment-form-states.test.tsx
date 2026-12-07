// @vitest-environment jsdom
import React from 'react';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter, Route, Routes, useLocation } from 'react-router-dom';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

const offers = vi.hoisted(() => ({ comprarOferta: vi.fn(), revalidarOferta: vi.fn(), useMediosPago: vi.fn() }));
vi.mock('../../src/api/endpoints/offers', () => offers);

import { ProblemDetailsError } from '../../src/api/problem-details';
import { CHECKOUT_FORM_ID } from '../../src/features/checkout/step-actions-context';
import { PaymentForm } from '../../src/features/checkout/PaymentForm';

const oferta = {
  ofertaId: 'o1',
  estado: 'EN_PAGO',
  trayectos: [{ itinerarioId: 'i1', numeroVuelo: 'RA100', origen: 'UIO', destino: 'GYE', salida: '2999-12-01T12:00:00.000Z', llegada: '2999-12-01T12:50:00.000Z' }],
} as never;

const orden = { ordenId: 'ord-1', numeroOrden: 'ORD-TEST', estado: 'EMITIDA' };

const Where: React.FC = () => <p data-testid="where">{useLocation().pathname + useLocation().search}</p>;

function renderForm(onSuccess = vi.fn()) {
  render(
    <MemoryRouter initialEntries={['/checkout/o1']}>
      <Routes>
        <Route
          path="/checkout/o1"
          element={
            <PaymentForm oferta={oferta} onSuccess={onSuccess} onBack={() => {}} onOfferUpdated={() => {}} />
          }
        />
        <Route path="*" element={<Where />} />
      </Routes>
    </MemoryRouter>,
  );
  return onSuccess;
}

function fillCard() {
  const set = (id: string, value: string) => fireEvent.change(document.getElementById(id)!, { target: { value } });
  set('card-number', '4111111111111111');
  set('card-holder', 'ANA PEREZ');
  set('card-expiry', '1235');
  set('card-cvv', '123');
}

const pay = () => fireEvent.submit(document.getElementById(CHECKOUT_FORM_ID)!);
const keyOfCall = (n: number) => offers.comprarOferta.mock.calls[n][2] as string;

describe('PaymentForm: purchase states', () => {
  beforeEach(() => {
    offers.comprarOferta.mockReset();
    offers.revalidarOferta.mockReset().mockResolvedValue({ vigente: true, cambioDePrecio: false });
    offers.useMediosPago.mockReturnValue({ data: [{ tipo: 'TARJETA', cuotasPermitidas: [1] }] });
  });
  afterEach(cleanup);

  it('shows the retry attempt while the client retries automatically', async () => {
    let finish: (value: unknown) => void = () => {};
    offers.comprarOferta.mockImplementation((_id, _dto, _key, onRetry?: (n: number) => void) => {
      onRetry?.(2);
      return new Promise((resolve) => {
        finish = resolve;
      });
    });
    const onSuccess = renderForm();
    fillCard();
    pay();
    expect(await screen.findByText('Reintentando el pago (intento 2)…')).toBeTruthy();
    finish(orden);
    await waitFor(() => expect(onSuccess).toHaveBeenCalledWith(orden));
  });

  it('a transient failure says the payment may still be processing and retries with the same key', async () => {
    offers.comprarOferta
      .mockRejectedValueOnce(new ProblemDetailsError({ status: 503, code: 'SERVICE_UNAVAILABLE' }, 'corr-1'))
      .mockResolvedValueOnce(orden);
    const onSuccess = renderForm();
    fillCard();
    pay();
    expect(await screen.findByText('No pudimos confirmar tu pago')).toBeTruthy();
    expect(screen.queryByText('No se pudo completar el pago')).toBeNull();
    expect(screen.getByText(/puede seguir procesándose/)).toBeTruthy();

    fireEvent.click(screen.getByRole('button', { name: /Reintentar el pago/ }));
    await waitFor(() => expect(onSuccess).toHaveBeenCalledWith(orden));
    expect(offers.comprarOferta).toHaveBeenCalledTimes(2);
    expect(keyOfCall(1)).toBe(keyOfCall(0));
  });

  it('a 401 is not shown as a failed payment and offers to recover the order', async () => {
    offers.comprarOferta.mockRejectedValueOnce(new ProblemDetailsError({ status: 401, code: 'UNAUTHORIZED' }));
    renderForm();
    fillCard();
    pay();
    expect(await screen.findByText('Tu sesión expiró; tu compra pudo haberse completado')).toBeTruthy();
    expect(screen.queryByText('No se pudo completar el pago')).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: /Recuperar mi orden/ }));
    expect((await screen.findByTestId('where')).textContent).toBe('/recuperar-orden');
  });

  it('a 401 goes to sign in with Mis órdenes as the destination', async () => {
    offers.comprarOferta.mockRejectedValueOnce(new ProblemDetailsError({ status: 401, code: 'UNAUTHORIZED' }));
    renderForm();
    fillCard();
    pay();
    fireEvent.click(await screen.findByRole('button', { name: 'Iniciar sesión' }));
    expect((await screen.findByTestId('where')).textContent).toBe('/login?next=%2Fmis-ordenes');
  });

  it('a declined payment is permanent: the usual alert and a new key for the next attempt', async () => {
    offers.comprarOferta
      .mockRejectedValueOnce(new ProblemDetailsError({ status: 402, code: 'PAYMENT_DECLINED' }, 'corr-2'))
      .mockResolvedValueOnce(orden);
    const onSuccess = renderForm();
    fillCard();
    pay();
    expect(await screen.findByText('No se pudo completar el pago')).toBeTruthy();
    expect(screen.queryByText('No pudimos confirmar tu pago')).toBeNull();

    fireEvent.change(document.getElementById('card-cvv')!, { target: { value: '123' } });
    pay();
    await waitFor(() => expect(onSuccess).toHaveBeenCalled());
    expect(keyOfCall(1)).not.toBe(keyOfCall(0));
  });
});
