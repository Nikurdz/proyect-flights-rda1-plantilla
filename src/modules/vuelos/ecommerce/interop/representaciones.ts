import type { DisponibilidadViewDto, ItinerarioDto, TarifasViewDto } from '../catalogo/dto/catalogo.dto';
import { formatAmount } from '../common/moneda.util';
import type { OrdenViewDto } from '../ordenes/dto/ordenes.dto';

/**
 * Representaciones alternativas de los recursos de vuelos (RDA3, semana 12: interoperabilidad).
 *
 * Son funciones puras: reciben la vista JSON que el servicio ya produjo y devuelven el mismo dato en otro formato.
 * No consultan la base ni deciden reglas de negocio:
 * - JSON-LD con el vocabulario schema.org (`application/ld+json`): `Flight`, `Offer`, `ItemList`, `FlightReservation`.
 * - HAL (`application/hal+json`): el recurso con `_links` y, en las listas, `_embedded`.
 * Sin esos `Accept` la respuesta sigue siendo el JSON de siempre (v1 no cambia).
 */

export type FormatoRepresentacion = 'json' | 'ld' | 'hal';

export const CONTENT_TYPE_JSON = 'application/json';
export const CONTENT_TYPE_LD = 'application/ld+json';
export const CONTENT_TYPE_HAL = 'application/hal+json';

/** Tipos alternativos que los endpoints negociables anuncian en Swagger (`@ApiProduces`). */
export const TIPOS_NEGOCIABLES = [CONTENT_TYPE_JSON, CONTENT_TYPE_LD, CONTENT_TYPE_HAL] as const;

/** Prefijo de las rutas v1 con el que se arman los enlaces HAL (el prefijo global `api` y la versión 1). */
export const BASE_API_V1 = '/api/v1';

const SCHEMA_ORG = 'https://schema.org';

type Enlace = { href: string; title?: string; method?: string };
type Json = Record<string, unknown>;

/**
 * Elige la representación según la cabecera `Accept`, respetando los valores `q`. Gana la de mayor `q`; a igual `q`,
 * la que aparece primero. `application/json`, el comodín total o de `application`, o la ausencia de cabecera dan 'json', que es la
 * respuesta por defecto: solo un Accept explícito de `ld+json` o `hal+json` la cambia.
 */
export function negociar(accept?: string | string[]): FormatoRepresentacion {
  const cabecera = Array.isArray(accept) ? accept.join(',') : accept;
  if (!cabecera || !cabecera.trim()) return 'json';
  let mejor: FormatoRepresentacion = 'json';
  let mejorQ = -1;
  for (const parte of cabecera.split(',')) {
    const [tipoCrudo, ...params] = parte.split(';');
    const tipo = tipoCrudo.trim().toLowerCase();
    const q = Number(params.map((p) => p.trim()).find((p) => p.startsWith('q='))?.slice(2) ?? '1');
    if (!Number.isFinite(q) || q <= 0) continue;
    let formato: FormatoRepresentacion | null = null;
    if (tipo === CONTENT_TYPE_LD) formato = 'ld';
    else if (tipo === CONTENT_TYPE_HAL) formato = 'hal';
    else if (tipo === CONTENT_TYPE_JSON || tipo === '*/*' || tipo === 'application/*') formato = 'json';
    if (formato && q > mejorQ) {
      mejor = formato;
      mejorQ = q;
    }
  }
  return mejor;
}

/** Content-Type de una representación. */
export function contentTypeDe(formato: FormatoRepresentacion): string {
  return formato === 'ld' ? CONTENT_TYPE_LD : formato === 'hal' ? CONTENT_TYPE_HAL : CONTENT_TYPE_JSON;
}

/** Lo mínimo que se necesita de la respuesta HTTP (Express la cumple) para anunciar el tipo negociado. */
export interface RespuestaConCabeceras {
  setHeader(nombre: string, valor: string): unknown;
}

/**
 * Devuelve la representación pedida y fija su `Content-Type`. Para 'json' devuelve el objeto original sin tocar
 * nada (ni cabeceras), de modo que la respuesta por defecto es idéntica byte a byte a la de antes. Las
 * representaciones se construyen de forma perezosa: solo se calcula la que se pide.
 */
export function responderNegociado<T>(
  formato: FormatoRepresentacion,
  res: RespuestaConCabeceras,
  json: T,
  representaciones: { ld: () => object; hal: () => object },
): T | object {
  if (formato === 'json') return json;
  res.setHeader('Content-Type', contentTypeDe(formato));
  res.setHeader('Vary', 'Accept');
  return representaciones[formato]();
}

// ---- schema.org / JSON-LD ----

/** Importe decimal ("345.00") desde unidades menores; el sistema vende solo en USD (2 decimales). */
export function precioDecimal(minor: number, moneda = 'USD'): string {
  return formatAmount(minor, moneda);
}

function aeropuertoLd(iata: string, nombre?: string, ciudad?: string): Json {
  return {
    '@type': 'Airport',
    iataCode: iata,
    ...(nombre ? { name: nombre } : {}),
    ...(ciudad ? { address: { '@type': 'PostalAddress', addressLocality: ciudad } } : {}),
  };
}

function aerolineaLd(operador: { codigo: string; nombre: string }): Json {
  return { '@type': 'Airline', iataCode: operador.codigo, name: operador.nombre };
}

/** `Offer` de schema.org: precio decimal en texto y moneda ISO 4217. */
function ofertaLd(monto: string, moneda: string, extra: Json = {}): Json {
  return { '@type': 'Offer', price: monto, priceCurrency: moneda, ...extra };
}

/** `Flight` de un itinerario del catálogo con su `Offer` (el menor precio por adulto con impuestos), sin `@context`. */
function vueloLd(it: ItinerarioDto): Json {
  return {
    '@type': 'Flight',
    '@id': `urn:uuid:${it.itinerarioId}`,
    flightNumber: it.numeroVuelo,
    provider: aerolineaLd(it.operador),
    departureAirport: aeropuertoLd(it.origen.iata, it.origen.nombre, it.origen.ciudad),
    arrivalAirport: aeropuertoLd(it.destino.iata, it.destino.nombre, it.destino.ciudad),
    departureTime: it.salida,
    arrivalTime: it.llegada,
    offers: ofertaLd(it.precioDesde.monto, it.precioDesde.moneda, {
      name: it.familiaDesde,
      availability: `${SCHEMA_ORG}/${it.agotado ? 'SoldOut' : 'InStock'}`,
    }),
  };
}

/** Un itinerario como JSON-LD: `Flight` con su `Offer`. */
export function itinerarioAJsonLd(it: ItinerarioDto): Json {
  return { '@context': SCHEMA_ORG, ...vueloLd(it) };
}

/** Los itinerarios de una búsqueda (todos los trayectos) como `ItemList` de `Flight`. */
export function disponibilidadAJsonLd(vista: DisponibilidadViewDto): Json {
  const itinerarios = vista.trayectos.flatMap((t) => t.itinerarios);
  return {
    '@context': SCHEMA_ORG,
    '@type': 'ItemList',
    numberOfItems: itinerarios.length,
    itemListElement: itinerarios.map((it, i) => ({ '@type': 'ListItem', position: i + 1, item: vueloLd(it) })),
  };
}

/**
 * Las familias tarifarias de un itinerario como `ItemList` de `Offer`: el precio es el total del grupo en el tramo
 * (con impuestos), `validThrough` la vigencia de la cotización y `itemOffered` el vuelo (`urn:uuid` del itinerario).
 */
export function tarifasAJsonLd(vista: TarifasViewDto): Json {
  return {
    '@context': SCHEMA_ORG,
    '@type': 'ItemList',
    numberOfItems: vista.familias.length,
    itemListElement: vista.familias.map((f, i) => ({
      '@type': 'ListItem',
      position: i + 1,
      item: ofertaLd(f.totalGrupo.monto, f.totalGrupo.moneda, {
        sku: f.codigo,
        name: f.nombre,
        validThrough: vista.vigenteHasta,
        availability: `${SCHEMA_ORG}/${f.asientosDisponibles > 0 ? 'InStock' : 'SoldOut'}`,
        itemOffered: { '@type': 'Flight', '@id': `urn:uuid:${vista.itinerarioId}` },
      }),
    })),
  };
}

/** Estado de la orden (máquina de estados de `ecom_ordenes`) → `ReservationStatusType` de schema.org. */
const ESTADO_RESERVA: Record<string, string> = {
  PENDIENTE_PAGO: 'ReservationPending',
  PAGO_EN_VERIFICACION: 'ReservationPending',
  PAGADA: 'ReservationConfirmed',
  EMITIDA: 'ReservationConfirmed',
  MODIFICADA: 'ReservationConfirmed',
  EN_VIAJE: 'ReservationConfirmed',
  COMPLETADA: 'ReservationConfirmed',
  DEVOLUCION_EN_CURSO: 'ReservationCancelled',
  REEMBOLSADA: 'ReservationCancelled',
  FALLIDA_COMPENSADA: 'ReservationCancelled',
  EXPIRADA: 'ReservationCancelled',
};

/** Estado de schema.org de una orden; un estado desconocido se trata como pendiente (nunca como confirmado). */
export function estadoReservaSchemaOrg(estado: string): string {
  return `${SCHEMA_ORG}/${ESTADO_RESERVA[estado] ?? 'ReservationPending'}`;
}

/**
 * La orden como `FlightReservation` de schema.org (estándar sectorial de reservas aéreas): número de orden, PNR,
 * estado, total y un `Flight` por tramo. Solo datos operativos: no incluye pasajeros, documentos, contacto ni pago
 * (`underName` se omite a propósito), de modo que la representación se puede compartir con un tercero.
 */
export function ordenAFlightReservation(orden: OrdenViewDto): Json {
  return {
    '@context': SCHEMA_ORG,
    '@type': 'FlightReservation',
    reservationNumber: orden.numeroOrden,
    ...(orden.pnr ? { reservationId: orden.pnr } : {}),
    reservationStatus: estadoReservaSchemaOrg(orden.estado),
    totalPrice: orden.total.monto,
    priceCurrency: orden.total.moneda,
    reservationFor: orden.itinerarios.map((t) => ({
      '@type': 'Flight',
      flightNumber: t.numeroVuelo,
      provider: aerolineaLd(t.operador),
      departureAirport: aeropuertoLd(t.origen),
      arrivalAirport: aeropuertoLd(t.destino),
      departureTime: t.salida,
      arrivalTime: t.llegada,
    })),
  };
}

// ---- HAL ----

/** Un recurso con sus enlaces: `{ ...recurso, _links }` (`self` es obligatorio). */
export function recursoAHal<T extends object>(recurso: T, links: { self: Enlace | string } & Record<string, Enlace | string>): T & { _links: Record<string, Enlace> } {
  return { ...recurso, _links: normalizarLinks(links) };
}

/**
 * Una colección: `_links.self` (y opcionalmente `collection`) y los elementos en `_embedded[nombre]`. Cada elemento
 * trae sus propios `_links` (lo arma quien llama con `recursoAHal`).
 */
export function listaAHal(opciones: { nombre: string; items: object[]; self: Enlace | string; links?: Record<string, Enlace | string>; propiedades?: Json }): Json {
  return {
    ...(opciones.propiedades ?? {}),
    _links: normalizarLinks({ self: opciones.self, ...(opciones.links ?? {}) }),
    _embedded: { [opciones.nombre]: opciones.items },
  };
}

function normalizarLinks(links: Record<string, Enlace | string>): Record<string, Enlace> {
  return Object.fromEntries(Object.entries(links).map(([rel, v]) => [rel, typeof v === 'string' ? { href: v } : v]));
}

/** El enlace de las tarifas de un itinerario. */
export function hrefTarifas(itinerarioId: string, base = BASE_API_V1): string {
  return `${base}/itinerarios/${itinerarioId}/tarifas`;
}

/**
 * La búsqueda en HAL: los campos de siempre, `_links.self` = la petición, y los itinerarios en
 * `_embedded.itinerarios` (cada uno con `_links.self` = sus tarifas, único recurso direccionable del itinerario, y
 * `_links.tarifas`). La vista original se conserva dentro del recurso para no perder información.
 */
export function disponibilidadAHal(vista: DisponibilidadViewDto, self: string, base = BASE_API_V1): Json {
  const items = vista.trayectos.flatMap((t) => t.itinerarios).map((it) => recursoAHal({ ...it }, { self: hrefTarifas(it.itinerarioId, base), tarifas: hrefTarifas(it.itinerarioId, base) }));
  return listaAHal({
    nombre: 'itinerarios',
    items,
    self,
    propiedades: { mercado: vista.mercado, moneda: vista.moneda, sinDisponibilidad: vista.sinDisponibilidad, trayectos: vista.trayectos.map((t) => ({ ...t, itinerarios: undefined })) },
  });
}

/** Las tarifas de un itinerario en HAL: `_links.self` y una `_embedded.familias` con un enlace de oferta por familia. */
export function tarifasAHal(vista: TarifasViewDto, self: string, base = BASE_API_V1): Json {
  const { familias, ...resto } = vista;
  return listaAHal({
    nombre: 'familias',
    items: familias.map((f) => recursoAHal({ ...f }, { self: `${self.split('?')[0]}#${f.codigo}` })),
    self,
    links: { itinerarios: `${base}/disponibilidad` },
    propiedades: resto,
  });
}

/** La orden del BFF web en HAL: la vista completa con `_links.self` y un enlace por acción disponible. */
export function ordenAHal<T extends { numeroOrden: string; acciones?: { codigo: string; metodo: string; href: string }[] }>(orden: T, base = BASE_API_V1): T & { _links: Record<string, Enlace> } {
  const acciones = Object.fromEntries((orden.acciones ?? []).map((a) => [a.codigo.toLowerCase(), { href: a.href, method: a.metodo } as Enlace]));
  return recursoAHal(orden, { self: `${base}/web/ordenes/${orden.numeroOrden}`, ...acciones });
}
