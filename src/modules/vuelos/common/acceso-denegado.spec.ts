import { reiniciarLimiteAccesosDenegados, registrarAccesoDenegado } from './acceso-denegado';
import { AccionTraza, setAccionSink } from './traza-acciones';

describe('registrarAccesoDenegado', () => {
  let acciones: AccionTraza[];
  beforeEach(() => {
    acciones = [];
    reiniciarLimiteAccesosDenegados();
    setAccionSink((a) => acciones.push(a));
  });
  afterEach(() => setAccionSink(null));

  const req = (path: string, originalUrl = path) => ({ method: 'GET', path, originalUrl }) as never;

  it('records status, method and path without the query string, and no actor when unknown', () => {
    registrarAccesoDenegado(req('/api/v1/admin/x', '/api/v1/admin/x?token=secreto'), 401, 'token_ausente');
    expect(acciones).toHaveLength(1);
    expect(acciones[0]).toMatchObject({ tipo: 'acceso.denegado', estado: 'ERROR', agregadoId: 'anonimo', resumen: 'http=401 GET /api/v1/admin/x motivo=token_ausente' });
    expect(acciones[0].actor).toBeUndefined();
    expect(JSON.stringify(acciones)).not.toContain('secreto');
  });

  it('names the actor when the token was valid', () => {
    registrarAccesoDenegado(req('/api/v1/admin/x'), 403, 'rol_insuficiente', { ownerId: 'cli-1', roles: ['CUSTOMER'] });
    expect(acciones[0].actor).toEqual({ id: 'cli-1', tipo: 'CUSTOMER' });
    expect(acciones[0].agregadoId).toBe('cli-1');
  });

  it('never fails the request when the sink throws, and is bounded per window', () => {
    setAccionSink(() => {
      throw new Error('db down');
    });
    expect(() => registrarAccesoDenegado(req('/x'), 401, 'm')).not.toThrow();
    setAccionSink((a) => acciones.push(a));
    for (let i = 0; i < 500; i += 1) registrarAccesoDenegado(req('/x'), 401, 'm');
    expect(acciones.length).toBeLessThanOrEqual(120);
  });
});
