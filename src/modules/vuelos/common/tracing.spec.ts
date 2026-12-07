import { atributosSeguros, conSpan, contextoDeTraza } from './tracing';

describe('tracing helpers', () => {
  it('only emits white-listed attributes and drops personal-looking values', () => {
    const out = atributosSeguros({
      'compra.oferta_id': 'abc',
      'compra.total_minor': 12345,
      'pago.estado': 'CAPTURADO',
      'pasajero.nombre': 'Ana',
      'compra.contacto': 'ana@example.com',
      'pago.token': 'tok_123',
      'error.code': undefined,
    });
    expect(out).toEqual({ 'compra.oferta_id': 'abc', 'compra.total_minor': 12345, 'pago.estado': 'CAPTURADO' });
  });

  it('runs the function and rethrows its error without an SDK (no-op spans)', async () => {
    await expect(conSpan('x', {}, () => 7)).resolves.toBe(7);
    await expect(conSpan('x', {}, () => Promise.reject(new Error('boom')))).rejects.toThrow('boom');
    expect(contextoDeTraza()).toEqual({});
  });
});
