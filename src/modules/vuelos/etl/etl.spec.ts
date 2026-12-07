import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { aplicarEventos, EventoFeed } from './cdc';
import { VueloCanonico } from './canonico';
import { validar } from './calidad';
import { consolidar } from './consolidar';
import { expandirFechasRelativas, leerLegado, parseCsv } from './csv';
import { ecuadorLocalAUtc, itinerariosDeRespuesta, mapearApi, mapearLegado, precioAMinor } from './transformar';

const fila = (o: Record<string, string> = {}) => ({ codigo: 'lt100', origen: 'uio', destino: 'gye', salida_local: '2026-12-10 07:00', llegada_local: '2026-12-10 07:50', precio: '74,50', moneda: 'usd', ...o });
const legado = (o: Record<string, string> = {}, linea = 2) => mapearLegado(fila(o), linea);
const api = (o: Record<string, unknown> = {}) =>
  mapearApi({ numeroVuelo: 'LA2500', origen: { iata: 'UIO' }, destino: { iata: 'GYE' }, salida: '2026-12-10T12:00:00.000Z', llegada: '2026-12-10T12:50:00.000Z', precioDesde: { moneda: 'USD', monto: '74.00' }, ...o }, 1);
const reglas = (c: ReturnType<typeof legado>) => validar(c).map((m) => m.regla);

describe('ETL catálogo · CSV', () => {
  it('parsea punto y coma, comillas, BOM y líneas en blanco', () => {
    const filas = parseCsv('\uFEFFa;b\r\n\r\n"x;y";"di ""hola"""\n', ';');
    expect(filas).toEqual([{ linea: 1, celdas: ['a', 'b'] }, { linea: 3, celdas: ['x;y', 'di "hola"'] }]);
  });
  it('lee con cabecera en minúsculas y completa con vacío las celdas que faltan', () => {
    const r = leerLegado('Codigo;Origen;Destino\nAV1;bog\n');
    expect(r).toEqual([{ linea: 2, fila: { codigo: 'AV1', origen: 'bog', destino: '' } }]);
  });
  it('expande {{D+n}} desde una fecha fija', () => {
    expect(expandirFechasRelativas('{{D+1}} y {{D+30}}', '2026-12-07')).toBe('2026-12-08 y 2027-01-06');
  });
  it('el CSV de ejemplo trae ~20 filas y con la fecha expandida todas son fechas reales', () => {
    const csv = expandirFechasRelativas(readFileSync(join(__dirname, '../../../../scripts/etl/fixtures/vuelos-legado.csv'), 'utf8'), '2026-12-07');
    expect(csv).not.toContain('{{');
    expect(leerLegado(csv).length).toBeGreaterThanOrEqual(20);
  });
});

describe('ETL catálogo · mapeo canónico', () => {
  it('legado: IATA en mayúsculas, hora de Ecuador a UTC y precio con coma a unidades menores', () => {
    const c = legado();
    expect(c).toMatchObject({ fuente: 'LEGADO', codigoVuelo: 'LT100', origen: 'UIO', destino: 'GYE', salidaUtc: '2026-12-10T12:00:00.000Z', llegadaUtc: '2026-12-10T12:50:00.000Z', precioMinor: 7450, moneda: 'USD' });
    expect(reglas(c)).toEqual([]);
  });
  it('api: monto "74.00" a 7400 y el instante normalizado', () => {
    expect(api()).toMatchObject({ fuente: 'API', codigoVuelo: 'LA2500', precioMinor: 7400, salidaUtc: '2026-12-10T12:00:00.000Z' });
  });
  it('precios: miles, signo y basura', () => {
    expect(precioAMinor('1.234,56')).toBe(123456);
    expect(precioAMinor('88')).toBe(8800);
    expect(precioAMinor('58,5')).toBe(5850);
    expect(precioAMinor('-10,00')).toBe(-1000);
    expect(precioAMinor('gratis')).toBeNull();
    expect(precioAMinor('')).toBeNull();
  });
  it('fecha local inexistente o con otro formato no se convierte', () => {
    expect(ecuadorLocalAUtc('2026-02-31 10:00')).toBeNull();
    expect(ecuadorLocalAUtc('31/12/2026 18:00')).toBeNull();
    expect(ecuadorLocalAUtc('2026-12-10 25:00')).toBeNull();
    expect(ecuadorLocalAUtc('2026-12-10 20:30')).toBe('2026-12-11T01:30:00.000Z');
  });
  it('extrae los itinerarios de ida y vuelta de la respuesta y tolera una mal formada', () => {
    expect(itinerariosDeRespuesta({ trayectos: [{ itinerarios: [{ numeroVuelo: 'A1' }] }, { itinerarios: [{ numeroVuelo: 'A2' }, {}] }] })).toHaveLength(3);
    expect(itinerariosDeRespuesta(null)).toEqual([]);
    expect(itinerariosDeRespuesta({ trayectos: [{}] })).toEqual([]);
  });
});

describe('ETL catálogo · reglas de calidad', () => {
  it('COMPLETITUD: campo faltante', () => expect(reglas(legado({ llegada_local: '' }))).toContain('COMPLETITUD'));
  it('FORMATO: fecha o precio ilegible', () => {
    expect(reglas(legado({ salida_local: '31/12/2026 18:00' }))).toContain('FORMATO');
    expect(reglas(legado({ precio: 'gratis' }))).toContain('FORMATO');
  });
  it('PRECIO_POSITIVO: cero y negativo', () => {
    expect(reglas(legado({ precio: '0,00' }))).toEqual(['PRECIO_POSITIVO']);
    expect(reglas(legado({ precio: '-5,00' }))).toEqual(['PRECIO_POSITIVO']);
  });
  it('MONEDA_USD: EUR rechazada', () => expect(reglas(legado({ moneda: 'eur' }))).toEqual(['MONEDA_USD']));
  it('IATA_VALIDO: desconocido, mal formado y origen = destino', () => {
    expect(reglas(legado({ destino: 'xyz' }))).toEqual(['IATA_VALIDO']);
    expect(reglas(legado({ destino: 'gy' }))).toEqual(['IATA_VALIDO']);
    expect(reglas(legado({ destino: 'uio' }))).toEqual(['IATA_VALIDO']);
  });
  it('SALIDA_ANTES_LLEGADA: llegada anterior o igual a la salida', () => {
    expect(reglas(legado({ llegada_local: '2026-12-10 06:10' }))).toEqual(['SALIDA_ANTES_LLEGADA']);
    expect(reglas(legado({ llegada_local: '2026-12-10 07:00' }))).toEqual(['SALIDA_ANTES_LLEGADA']);
  });
  it('un registro puede incumplir varias reglas a la vez', () => {
    expect(reglas(legado({ moneda: 'EUR', precio: '-1,00', destino: 'xyz' })).sort()).toEqual(['IATA_VALIDO', 'MONEDA_USD', 'PRECIO_POSITIVO']);
  });
  it('un itinerario de la API también pasa por las reglas', () => {
    expect(validar(api({ precioDesde: { moneda: 'USD', monto: '0.00' } })).map((m) => m.regla)).toEqual(['PRECIO_POSITIVO']);
    expect(validar(api())).toEqual([]);
  });
});

describe('ETL catálogo · consolidación', () => {
  const ahora = new Date('2026-12-07T00:00:00Z');
  it('la API gana sobre el legado aunque el legado venga primero; el perdedor va al dead-letter como UNICIDAD', () => {
    const delLegado = legado({ codigo: 'LA2500', salida_local: '2026-12-10 07:00', llegada_local: '2026-12-10 07:50', precio: '70,00' });
    const r = consolidar([delLegado, api()], { ahora });
    expect(r.vuelos).toHaveLength(1);
    expect(r.vuelos[0]).toMatchObject({ fuente: 'API', precioMinor: 7400 });
    expect(r.deadLetter).toHaveLength(1);
    expect(r.deadLetter[0]).toMatchObject({ fuente: 'LEGADO', codigoVuelo: 'LA2500' });
    expect(r.deadLetter[0].motivos[0]).toMatchObject({ regla: 'UNICIDAD' });
    expect(r.porFuente.LEGADO).toMatchObject({ leidos: 1, validos: 0, rechazados: 1, duplicados: 1 });
    expect(r.porFuente.API.validos).toBe(1);
  });
  it('dentro de la misma fuente gana el primero', () => {
    const r = consolidar([legado({ precio: '10,00' }, 2), legado({ precio: '20,00' }, 3)], { ahora });
    expect(r.vuelos.map((v) => v.precioMinor)).toEqual([1000]);
    expect(r.deadLetter[0].referencia).toBe(3);
  });
  it('mismo código con otra salida no es duplicado', () => {
    expect(consolidar([legado(), legado({ salida_local: '2026-12-11 07:00', llegada_local: '2026-12-11 07:50' })], { ahora }).vuelos).toHaveLength(2);
  });
  it('los inválidos nunca detienen el lote y quedan con motivo, línea y registro crudo', () => {
    const r = consolidar([legado(), legado({ codigo: 'lt101', precio: '-1,00' }, 3), legado({ codigo: 'lt102', moneda: 'EUR' }, 4)], { ahora });
    expect(r.vuelos).toHaveLength(1);
    expect(r.deadLetter.map((d) => [d.referencia, d.motivos[0].regla])).toEqual([[3, 'PRECIO_POSITIVO'], [4, 'MONEDA_USD']]);
    expect(r.deadLetter[0].crudo).toMatchObject({ codigo: 'lt101' });
    expect(r.deadLetter[0].rechazadoEn).toBe(ahora.toISOString());
    expect(r.porRegla).toEqual({ PRECIO_POSITIVO: 1, MONEDA_USD: 1 });
    expect(r.porFuente.LEGADO).toMatchObject({ leidos: 3, validos: 1, rechazados: 2 });
  });
  it('todo registro leído queda en el catálogo o en el dead-letter (nada se pierde en silencio) con el CSV de ejemplo', () => {
    const csv = expandirFechasRelativas(readFileSync(join(__dirname, '../../../../scripts/etl/fixtures/vuelos-legado.csv'), 'utf8'), '2026-12-07');
    const filas = leerLegado(csv);
    const r = consolidar(filas.map(({ linea, fila: f }) => mapearLegado(f, linea)), { ahora });
    expect(r.vuelos.length + r.deadLetter.length).toBe(filas.length);
    expect(r.vuelos.length).toBeGreaterThanOrEqual(7);
    const usadas = new Set(r.deadLetter.flatMap((d) => d.motivos.map((m) => m.regla)));
    for (const regla of ['COMPLETITUD', 'FORMATO', 'PRECIO_POSITIVO', 'MONEDA_USD', 'IATA_VALIDO', 'SALIDA_ANTES_LLEGADA', 'UNICIDAD']) expect(usadas).toContain(regla);
  });
});

describe('ETL catálogo · CDC', () => {
  const tienda: VueloCanonico[] = [
    { codigoVuelo: 'LA2500', origen: 'UIO', destino: 'GYE', salidaUtc: '2026-12-10T12:00:00.000Z', llegadaUtc: '2026-12-10T12:50:00.000Z', precioMinor: 7400, moneda: 'USD', fuente: 'API' },
    { codigoVuelo: 'LA2500', origen: 'UIO', destino: 'GYE', salidaUtc: '2026-12-11T12:00:00.000Z', llegadaUtc: '2026-12-11T12:50:00.000Z', precioMinor: 7400, moneda: 'USD', fuente: 'API' },
  ];
  const ev = (type: string, data: Record<string, unknown>, id = 'e1', time = '2026-12-08T00:00:00Z'): EventoFeed => ({ id, type: `ec.edu.epn.booking.vuelos.${type}`, time, data });

  it('flight.cancelled marca el primer vuelo futuro con ese código y no toca la entrada', () => {
    const r = aplicarEventos(tienda, [ev('flight.cancelled', { flightNumber: 'LA2500' })]);
    expect(r.vuelos[0]).toMatchObject({ estado: 'CANCELADO', ultimoEvento: 'e1' });
    expect(r.vuelos[1].estado).toBeUndefined();
    expect(tienda[0].estado).toBeUndefined();
    expect(r.aplicados).toBe(1);
    expect(r.bitacora[0]).toMatch(/^APLICADO flight\.cancelled e1/);
  });
  it('flight.schedule_changed mueve la salida y conserva la duración', () => {
    const r = aplicarEventos(tienda, [ev('flight.schedule_changed', { flightNumber: 'LA2500', newDepartureAt: '2026-12-11T14:00:00Z' })]);
    expect(r.vuelos[1]).toMatchObject({ salidaUtc: '2026-12-11T14:00:00.000Z', llegadaUtc: '2026-12-11T14:50:00.000Z' });
    expect(r.vuelos[0].salidaUtc).toBe('2026-12-10T12:00:00.000Z');
  });
  it('flight.status_changed aplica retraso estimado y estado', () => {
    const r = aplicarEventos(tienda, [ev('flight.status_changed', { flightNumber: 'LA2500', date: '2026-12-10', newStatus: 'DELAYED', delayMinutes: 30, estimatedDepartureAt: '2026-12-10T12:30:00Z', estimatedArrivalAt: '2026-12-10T13:20:00Z' })]);
    expect(r.vuelos[0]).toMatchObject({ estado: 'RETRASADO', salidaUtc: '2026-12-10T12:30:00.000Z', llegadaUtc: '2026-12-10T13:20:00.000Z' });
  });
  it('con subject coincide por vueloId y no por la heurística del primer vuelo futuro', () => {
    const conId: VueloCanonico[] = [{ ...tienda[0], vueloId: 'id-1' }, { ...tienda[1], vueloId: 'id-2' }];
    const r = aplicarEventos(conId, [{ ...ev('flight.cancelled', { flightNumber: 'LA2500' }), subject: 'id-2' }]);
    expect(r.vuelos[1].estado).toBe('CANCELADO');
    expect(r.vuelos[0].estado).toBeUndefined();
    expect(r.bitacora[0]).toContain('(por id)');
  });
  it('sin subject, o con un subject que no está en el catálogo, usa la heurística', () => {
    const conId: VueloCanonico[] = [{ ...tienda[0], vueloId: 'id-1' }, { ...tienda[1], vueloId: 'id-2' }];
    const sin = aplicarEventos(conId, [ev('flight.cancelled', { flightNumber: 'LA2500' })]);
    expect(sin.vuelos[0].estado).toBe('CANCELADO');
    expect(sin.bitacora[0]).toContain('(heurística)');
    const desconocido = aplicarEventos(conId, [{ ...ev('flight.cancelled', { flightNumber: 'LA2500' }), subject: 'otro' }]);
    expect(desconocido.vuelos[0].estado).toBe('CANCELADO');
    expect(desconocido.bitacora[0]).toContain('(heurística)');
  });
  it('ignora y registra los eventos de reserva, los vuelos desconocidos y los datos incompletos', () => {
    const r = aplicarEventos(tienda, [ev('booking.confirmed', { pnr: 'ABC' }, 'b1'), ev('flight.cancelled', { flightNumber: 'ZZ9' }, 'f1'), ev('flight.cancelled', {}, 'f2'), ev('flight.schedule_changed', { flightNumber: 'LA2500' }, 'f3')]);
    expect(r.aplicados).toBe(0);
    expect(r.ignorados).toBe(4);
    expect(r.bitacora.every((l) => l.startsWith('IGNORADO'))).toBe(true);
    expect(r.vuelos).toEqual(tienda);
  });
});
