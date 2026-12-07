import { inyectarCaos } from '../../common/caos';
import type { Orden } from '../ordenes/entities/orden.entity';
import type { OrdenViewDto } from '../ordenes/dto/ordenes.dto';
import { BffOrdenesService, ESTADO_VUELO_TIMEOUT_MS, MOTIVO_ESTADO_VUELO } from './bff-ordenes.service';

jest.mock('../../common/caos', () => ({ inyectarCaos: jest.fn().mockResolvedValue(undefined) }));

const orden = { ordenId: 'o-1', numeroOrden: 'ORD-1', moneda: 'USD', totalMinor: 1000 } as unknown as Orden;
const itinerario = { numeroVuelo: 'LA800', operador: { codigo: 'LA', nombre: 'RAM' }, origen: 'UIO', destino: 'GYE', salida: '2099-01-01T10:00:00Z', llegada: '2099-01-01T11:00:00Z', familia: 'BASIC' };
const sinEstado = { numeroOrden: 'ORD-1', estado: 'EMITIDA', total: { moneda: 'USD', monto: '10.00' }, itinerarios: [itinerario], pasajeros: [] } as unknown as OrdenViewDto;
const conEstado = { ...sinEstado, itinerarios: [{ ...itinerario, estadoVuelo: 'SCHEDULED' }] } as unknown as OrdenViewDto;

function crear(vista: jest.Mock) {
  const ordenesService = { ordenPropia: jest.fn().mockResolvedValue(orden), vista };
  const repo = { manager: { findOne: jest.fn().mockResolvedValue(null) } };
  const config = { postSale: {} };
  const servicio = new BffOrdenesService(repo as never, ordenesService as never, config as never);
  return { servicio, vista };
}

describe('BffOrdenesService.webDetalle: degradación del estado de vuelo', () => {
  const auth = { ownerId: 'u-1' } as never;
  beforeEach(() => jest.mocked(inyectarCaos).mockReset().mockResolvedValue(undefined));

  it('sin fallo devuelve la respuesta de siempre, sin degradado ni motivo', async () => {
    const { servicio } = crear(jest.fn().mockResolvedValue(conEstado));
    const r = await servicio.webDetalle(auth, 'ORD-1');
    expect(r.itinerarios[0].estadoVuelo).toBe('SCHEDULED');
    expect(r).not.toHaveProperty('degradado');
    expect(r).not.toHaveProperty('motivo');
    expect(inyectarCaos).toHaveBeenCalledWith('estado-vuelo');
  });

  it('si el estado falla devuelve la orden con estadoVuelo null, degradado y motivo', async () => {
    const vista = jest.fn().mockImplementation((_o, opciones) => (opciones?.conEstadoVuelo ? Promise.reject(new Error('boom')) : Promise.resolve(sinEstado)));
    const { servicio } = crear(vista);
    const r = await servicio.webDetalle(auth, 'ORD-1');
    expect(r.degradado).toBe(true);
    expect(r.motivo).toBe(MOTIVO_ESTADO_VUELO);
    expect(r.itinerarios[0].estadoVuelo).toBeNull();
    expect(r.numeroOrden).toBe('ORD-1');
  });

  it('si el caos inyecta un fallo degrada igual', async () => {
    jest.mocked(inyectarCaos).mockRejectedValue(new Error('caos'));
    const { servicio } = crear(jest.fn().mockResolvedValue(sinEstado));
    const r = await servicio.webDetalle(auth, 'ORD-1');
    expect(r.degradado).toBe(true);
    expect(r.itinerarios[0].estadoVuelo).toBeNull();
  });

  it('si tarda más que el límite degrada sin esperar', async () => {
    jest.useFakeTimers();
    try {
      const vista = jest.fn().mockImplementation((_o, opciones) => (opciones?.conEstadoVuelo ? new Promise(() => undefined) : Promise.resolve(sinEstado)));
      const { servicio } = crear(vista);
      const promesa = servicio.webDetalle(auth, 'ORD-1');
      await jest.advanceTimersByTimeAsync(ESTADO_VUELO_TIMEOUT_MS + 10);
      const r = await promesa;
      expect(r.degradado).toBe(true);
      expect(r.itinerarios[0].estadoVuelo).toBeNull();
    } finally {
      jest.useRealTimers();
    }
  });

  it('un error de la vista básica no se disfraza de degradación', async () => {
    const { servicio } = crear(jest.fn().mockRejectedValue(new Error('db down')));
    await expect(servicio.webDetalle(auth, 'ORD-1')).rejects.toThrow('db down');
  });
});
