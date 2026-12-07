import { Candidato, Motivo, VueloCanonico } from './canonico';

/** Aeropuertos de la red (los mismos de `UTC_OFFSET` del seed: cualquier ruta del seed usa uno de ellos). */
export const IATA_CONOCIDOS: ReadonlySet<string> = new Set([
  'BOG', 'MDE', 'CLO', 'CTG', 'UIO', 'GYE', 'CUE', 'LOH', 'MEC', 'ESM', 'LGQ', 'OCC', 'GPS', 'SCY', 'LIM', 'CUZ', 'PTY', 'SCL', 'EZE', 'GRU', 'MIA', 'MAD',
]);

const FORMATO_IATA = /^[A-Z]{3}$/;
const FORMATO_CODIGO_VUELO = /^[A-Z0-9]{2}\d{1,4}$/;

/** Reglas de calidad de un registro. Devuelve todos los motivos (vacío = válido); nunca lanza. */
export function validar(c: Candidato, iataValidos: ReadonlySet<string> = IATA_CONOCIDOS): Motivo[] {
  const motivos: Motivo[] = [];
  if (c.faltantes.length) motivos.push({ regla: 'COMPLETITUD', detalle: `faltan: ${c.faltantes.join(', ')}` });
  if (c.malFormados.length) motivos.push({ regla: 'FORMATO', detalle: `no se pudo interpretar: ${c.malFormados.join(', ')}` });
  if (c.codigoVuelo && !FORMATO_CODIGO_VUELO.test(c.codigoVuelo)) motivos.push({ regla: 'FORMATO', detalle: `codigoVuelo "${c.codigoVuelo}" no tiene forma de número de vuelo` });

  if (c.precioMinor !== null && c.precioMinor <= 0) motivos.push({ regla: 'PRECIO_POSITIVO', detalle: `precio ${c.precioMinor / 100} no es mayor que 0` });
  if (c.moneda && c.moneda !== 'USD') motivos.push({ regla: 'MONEDA_USD', detalle: `moneda ${c.moneda}: la plataforma solo vende en USD` });

  for (const [campo, valor] of [['origen', c.origen], ['destino', c.destino]] as const) {
    if (valor && !iataValidos.has(valor)) motivos.push({ regla: 'IATA_VALIDO', detalle: `${campo} "${valor}" ${FORMATO_IATA.test(valor) ? 'no está en el catálogo de aeropuertos' : 'no es un código IATA de 3 letras'}` });
  }
  if (c.origen && c.origen === c.destino) motivos.push({ regla: 'IATA_VALIDO', detalle: 'origen y destino son el mismo aeropuerto' });

  if (c.salidaUtc && c.llegadaUtc && !(new Date(c.salidaUtc).getTime() < new Date(c.llegadaUtc).getTime())) {
    motivos.push({ regla: 'SALIDA_ANTES_LLEGADA', detalle: `salida ${c.salidaUtc} no es anterior a llegada ${c.llegadaUtc}` });
  }
  return motivos;
}

/** Candidato que pasó todas las reglas → registro canónico. Solo se llama con `validar(c).length === 0`. */
export function aCanonico(c: Candidato): VueloCanonico {
  return {
    codigoVuelo: c.codigoVuelo,
    origen: c.origen,
    destino: c.destino,
    salidaUtc: c.salidaUtc as string,
    llegadaUtc: c.llegadaUtc as string,
    precioMinor: c.precioMinor as number,
    moneda: 'USD',
    fuente: c.fuente,
    ...(c.vueloId ? { vueloId: c.vueloId } : {}),
  };
}

export const claveVuelo = (v: Pick<VueloCanonico, 'codigoVuelo' | 'salidaUtc'>): string => `${v.codigoVuelo}|${v.salidaUtc}`;
