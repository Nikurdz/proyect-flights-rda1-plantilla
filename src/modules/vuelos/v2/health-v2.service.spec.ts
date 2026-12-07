import { circuitos } from '../common/circuitos';
import { VuelosConfig } from '../common/vuelos-config';
import { HealthV2Service } from './health-v2.service';

describe('HealthV2Service circuit_breaker_estado', () => {
  const dataSource = {
    query: async () => [],
    getRepository: () => ({ count: async () => 0, createQueryBuilder: () => ({ where: () => ({ getCount: async () => 0 }) }) }),
  };
  const servicio = () => new HealthV2Service(dataSource as never, { nodeId: 'N' } as VuelosConfig);
  afterEach(() => circuitos.limpiar());

  it('is CLOSED with no circuit open and mirrors the worst real state otherwise', async () => {
    const health = servicio();
    expect((await health.check()).circuit_breaker_estado).toBe('CLOSED');

    const opciones = { opciones: { volumen: 2, resetMs: 60_000 } };
    for (let i = 0; i < 2; i++) await circuitos.ejecutar('booking-stock', () => Promise.reject(new Error('down')), opciones).catch(() => undefined);
    expect((await health.check()).circuit_breaker_estado).toBe('OPEN');
  });

  it('ignores the webhook subscriber circuits: a dead subscriber does not make the node read OPEN', async () => {
    const opciones = { opciones: { volumen: 2, resetMs: 60_000 } };
    for (let i = 0; i < 2; i++) await circuitos.ejecutar('webhook:suscriptor.example', () => Promise.reject(new Error('down')), opciones).catch(() => undefined);
    expect(circuitos.estado('webhook:suscriptor.example')).toBe('ABIERTO');
    expect((await servicio().check()).circuit_breaker_estado).toBe('CLOSED');
  });
});
