import { ECUADOR_UTC_OFFSET_HOURS, isDateOnly } from '../common/date.util';
import { toMinorUnits } from '../common/money.util';
import { Candidato, FilaLegado, ItinerarioApi } from './canonico';

const LOCAL_DATETIME = /^(\d{4}-\d{2}-\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?$/;

/** "2026-12-10 07:30" (hora de Ecuador) → "2026-12-10T12:30:00.000Z"; null si no es una fecha-hora real. */
export function ecuadorLocalAUtc(valor: string): string | null {
  const m = LOCAL_DATETIME.exec(valor.trim());
  if (!m || !isDateOnly(m[1])) return null;
  const [h, min, s] = [Number(m[2]), Number(m[3]), Number(m[4] ?? 0)];
  if (h > 23 || min > 59 || s > 59) return null;
  const base = new Date(`${m[1]}T00:00:00.000Z`).getTime();
  return new Date(base + ((h - ECUADOR_UTC_OFFSET_HOURS) * 60 + min) * 60_000 + s * 1000).toISOString();
}

/** Instante ISO con zona (lo que devuelve la API) → UTC normalizado; null si no se puede leer o no trae zona. */
export function isoAUtc(valor: string): string | null {
  if (!/(Z|[+-]\d{2}:?\d{2})$/.test(valor.trim())) return null;
  const t = new Date(valor).getTime();
  return Number.isNaN(t) ? null : new Date(t).toISOString();
}

/**
 * Precio de texto a unidades menores. Acepta "1.234,50", "88,5", "88.50", "-5,00"; null si no es un número.
 * El signo se conserva: la regla de precio positivo lo rechaza, no el parseo.
 */
export function precioAMinor(valor: string): number | null {
  let t = valor.trim().replace(/\s/g, '').replace(/^\$/, '');
  if (t === '') return null;
  const negativo = t.startsWith('-');
  if (negativo || t.startsWith('+')) t = t.slice(1);
  // Último separador decimal: coma o punto; el otro es de miles.
  const coma = t.lastIndexOf(',');
  const punto = t.lastIndexOf('.');
  if (coma > punto) t = t.replace(/\./g, '').replace(',', '.');
  else t = t.replace(/,/g, '');
  try {
    const minor = toMinorUnits(t);
    return negativo ? -minor : minor;
  } catch {
    return null;
  }
}

const codigo = (v: unknown): string => (typeof v === 'string' ? v.trim().toUpperCase().replace(/\s+/g, '') : '');

function candidato(base: Pick<Candidato, 'fuente' | 'referencia' | 'crudo'>, c: { codigoVuelo: string; origen: string; destino: string; salida: string; llegada: string; precio: string; moneda: string }, parse: { salida: (v: string) => string | null; llegada: (v: string) => string | null }): Candidato {
  const faltantes: string[] = [];
  const malFormados: string[] = [];
  const requerido: [string, string][] = [['codigoVuelo', c.codigoVuelo], ['origen', c.origen], ['destino', c.destino], ['salida', c.salida], ['llegada', c.llegada], ['precio', c.precio], ['moneda', c.moneda]];
  for (const [nombre, valor] of requerido) if (valor.trim() === '') faltantes.push(nombre);
  const salidaUtc = c.salida.trim() === '' ? null : parse.salida(c.salida);
  const llegadaUtc = c.llegada.trim() === '' ? null : parse.llegada(c.llegada);
  const precioMinor = c.precio.trim() === '' ? null : precioAMinor(c.precio);
  if (c.salida.trim() !== '' && salidaUtc === null) malFormados.push('salida');
  if (c.llegada.trim() !== '' && llegadaUtc === null) malFormados.push('llegada');
  if (c.precio.trim() !== '' && precioMinor === null) malFormados.push('precio');
  return { ...base, codigoVuelo: c.codigoVuelo, origen: c.origen, destino: c.destino, salidaUtc, llegadaUtc, precioMinor, moneda: c.moneda, faltantes, malFormados };
}

/** Fila del CSV legado (`codigo;origen;destino;salida_local;llegada_local;precio;moneda`) → candidato canónico. */
export function mapearLegado(fila: FilaLegado, linea: number): Candidato {
  return candidato(
    { fuente: 'LEGADO', referencia: linea, crudo: fila },
    { codigoVuelo: codigo(fila.codigo), origen: codigo(fila.origen), destino: codigo(fila.destino), salida: fila.salida_local ?? '', llegada: fila.llegada_local ?? '', precio: fila.precio ?? '', moneda: codigo(fila.moneda) },
    { salida: ecuadorLocalAUtc, llegada: ecuadorLocalAUtc },
  );
}

/** Itinerario de `GET /disponibilidad` → candidato canónico. */
export function mapearApi(it: ItinerarioApi, posicion: number): Candidato {
  const c = candidato(
    { fuente: 'API', referencia: posicion, crudo: it },
    {
      codigoVuelo: codigo(it.numeroVuelo),
      origen: codigo(it.origen?.iata),
      destino: codigo(it.destino?.iata),
      salida: it.salida ?? '',
      llegada: it.llegada ?? '',
      precio: it.precioDesde?.monto ?? '',
      moneda: codigo(it.precioDesde?.moneda),
    },
    { salida: isoAUtc, llegada: isoAUtc },
  );
  if (typeof it.itinerarioId === 'string' && it.itinerarioId.trim() !== '') c.vueloId = it.itinerarioId.trim();
  return c;
}

/** Todos los itinerarios de una respuesta de `GET /disponibilidad` (ida y vuelta); tolera una respuesta mal formada. */
export function itinerariosDeRespuesta(respuesta: unknown): ItinerarioApi[] {
  const trayectos = (respuesta as { trayectos?: unknown })?.trayectos;
  if (!Array.isArray(trayectos)) return [];
  return trayectos.flatMap((t: { itinerarios?: unknown }) => (Array.isArray(t?.itinerarios) ? (t.itinerarios as ItinerarioApi[]) : []));
}
