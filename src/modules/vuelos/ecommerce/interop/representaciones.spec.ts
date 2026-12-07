import Ajv from 'ajv';
import type { DisponibilidadViewDto, TarifasViewDto } from '../catalogo/dto/catalogo.dto';
import type { OrdenViewDto } from '../ordenes/dto/ordenes.dto';
import {
  disponibilidadAHal,
  disponibilidadAJsonLd,
  itinerarioAJsonLd,
  negociar,
  ordenAFlightReservation,
  ordenAHal,
  precioDecimal,
  responderNegociado,
  tarifasAHal,
  tarifasAJsonLd,
} from './representaciones';

const ID = '9d3f6a10-7b2e-4f8a-bc11-2a6e5d4c3b21';
const itinerario = {
  itinerarioId: ID,
  numeroVuelo: 'LA800',
  operador: { codigo: 'LA', nombre: 'RAM Alliance' },
  origen: { iata: 'UIO', ciudad: 'Quito', nombre: 'Mariscal Sucre' },
  destino: { iata: 'GYE', ciudad: 'Guayaquil', nombre: 'José Joaquín de Olmedo' },
  salida: '2099-01-01T13:05:00Z',
  llegada: '2099-01-01T14:00:00Z',
  duracionMinutos: 55,
  escalas: 0,
  cruceDeDia: false,
  precioDesde: { moneda: 'USD', monto: '86.40' },
  familiaDesde: 'BASIC',
  distintivos: [],
  ultimosAsientos: false,
  agotado: false,
} as unknown as DisponibilidadViewDto['trayectos'][number]['itinerarios'][number];

const disponibilidad = { mercado: 'ec', moneda: 'USD', sinDisponibilidad: false, trayectos: [{ sentido: 'IDA', origen: 'UIO', destino: 'GYE', fecha: '2099-01-01', itinerarios: [itinerario] }] } as unknown as DisponibilidadViewDto;
const tarifas = {
  itinerarioId: ID,
  mercado: 'ec',
  moneda: 'USD',
  vigenteHasta: '2099-01-01T00:00:00Z',
  familias: [{ codigo: 'BASIC', nombre: 'Basic', cabina: 'ECONOMY', precioPorPasajero: [], totalGrupo: { moneda: 'USD', monto: '86.40' }, condiciones: {}, asientosDisponibles: 12 }],
} as unknown as TarifasViewDto;

const orden = {
  ordenId: 'o-1',
  numeroOrden: 'ORD-7K3M9PQ2XA',
  pnr: 'ABC234',
  estado: 'EMITIDA',
  mercado: 'ec',
  total: { moneda: 'USD', monto: '386.40' },
  itinerarios: [{ numeroVuelo: 'LA800', operador: { codigo: 'LA', nombre: 'RAM Alliance' }, origen: 'UIO', destino: 'GYE', salida: '2099-01-01T13:05:00Z', llegada: '2099-01-01T14:00:00Z', familia: 'BASIC' }],
  pasajeros: [{ id: 'p-1', tipo: 'ADT', nombres: 'David', apellidos: 'Tapia', eTicket: '0451234567890', qr: 'v1.x.y.z' }],
  contacto: { correo: 'david@mail.com', telefono: '+593999999999' },
  bookingId: 'b-1',
  pago: { marca: 'VISA', ultimos4: '4242', cuotas: 1 },
  creadaEn: '2026-11-04T15:20:01Z',
  historial: [],
  acciones: [{ codigo: 'CANCELAR', metodo: 'POST', href: '/api/v1/bookings/b-1/cancel', requiereIdempotencia: true }],
} as unknown as OrdenViewDto & { acciones: { codigo: string; metodo: string; href: string }[] };

const ajv = new Ajv({ strict: false });
const esquemaVuelo = {
  type: 'object',
  required: ['@type', 'flightNumber', 'provider', 'departureAirport', 'arrivalAirport', 'departureTime', 'arrivalTime', 'offers'],
  properties: {
    '@type': { const: 'Flight' },
    provider: { type: 'object', required: ['@type', 'iataCode'], properties: { '@type': { const: 'Airline' } } },
    departureAirport: { type: 'object', required: ['@type', 'iataCode'], properties: { '@type': { const: 'Airport' }, iataCode: { type: 'string', pattern: '^[A-Z]{3}$' } } },
    arrivalAirport: { type: 'object', required: ['@type', 'iataCode'], properties: { '@type': { const: 'Airport' }, iataCode: { type: 'string', pattern: '^[A-Z]{3}$' } } },
    departureTime: { type: 'string', pattern: 'Z$' },
    arrivalTime: { type: 'string', pattern: 'Z$' },
    offers: {
      type: 'object',
      required: ['@type', 'price', 'priceCurrency', 'availability'],
      properties: { '@type': { const: 'Offer' }, price: { type: 'string', pattern: '^\\d+\\.\\d{2}$' }, priceCurrency: { const: 'USD' }, availability: { enum: ['https://schema.org/InStock', 'https://schema.org/SoldOut'] } },
    },
  },
};
const esquemaLista = {
  type: 'object',
  required: ['@context', '@type', 'numberOfItems', 'itemListElement'],
  properties: { '@context': { const: 'https://schema.org' }, '@type': { const: 'ItemList' }, itemListElement: { type: 'array', items: { type: 'object', required: ['@type', 'position', 'item'] } } },
};
const esquemaReserva = {
  type: 'object',
  required: ['@context', '@type', 'reservationNumber', 'reservationId', 'reservationStatus', 'reservationFor'],
  properties: {
    '@context': { const: 'https://schema.org' },
    '@type': { const: 'FlightReservation' },
    reservationStatus: { enum: ['https://schema.org/ReservationConfirmed', 'https://schema.org/ReservationCancelled', 'https://schema.org/ReservationPending'] },
    reservationFor: { type: 'array', minItems: 1, items: { type: 'object', required: ['@type', 'flightNumber'], properties: { '@type': { const: 'Flight' } } } },
  },
};
const esquemaHal = { type: 'object', required: ['_links'], properties: { _links: { type: 'object', required: ['self'], properties: { self: { type: 'object', required: ['href'], properties: { href: { type: 'string', minLength: 1 } } } } } } };
const valido = (esquema: object, dato: unknown) => {
  const v = ajv.compile(esquema);
  const ok = v(dato);
  if (!ok) throw new Error(JSON.stringify(v.errors));
  return ok;
};

describe('negociar', () => {
  it('sin Accept o con los genéricos devuelve json', () => {
    for (const a of [undefined, '', '*/*', 'application/json', 'text/html,application/xhtml+xml,*/*;q=0.8', 'application/*']) expect(negociar(a)).toBe('json');
  });
  it('detecta ld+json y hal+json', () => {
    expect(negociar('application/ld+json')).toBe('ld');
    expect(negociar('application/hal+json')).toBe('hal');
    expect(negociar('Application/LD+JSON; charset=utf-8')).toBe('ld');
  });
  it('respeta q y el orden', () => {
    expect(negociar('application/json;q=0.5, application/ld+json')).toBe('ld');
    expect(negociar('application/ld+json;q=0.2, application/hal+json;q=0.9')).toBe('hal');
    expect(negociar('application/json, application/ld+json')).toBe('json');
    expect(negociar('application/ld+json;q=0, application/json')).toBe('json');
  });
});

describe('JSON-LD schema.org', () => {
  it('un itinerario es un Flight con su Offer en USD', () => {
    const ld = itinerarioAJsonLd(itinerario);
    expect(ld['@context']).toBe('https://schema.org');
    expect(ld['@type']).toBe('Flight');
    valido(esquemaVuelo, ld);
    expect((ld.offers as { priceCurrency: string }).priceCurrency).toBe('USD');
  });

  it('marca SoldOut un itinerario agotado', () => {
    const ld = itinerarioAJsonLd({ ...itinerario, agotado: true });
    expect((ld.offers as { availability: string }).availability).toBe('https://schema.org/SoldOut');
  });

  it('la búsqueda es un ItemList de Flight', () => {
    const ld = disponibilidadAJsonLd(disponibilidad);
    valido(esquemaLista, ld);
    expect(ld.numberOfItems).toBe(1);
    const item = (ld.itemListElement as { item: unknown }[])[0].item;
    valido(esquemaVuelo, item);
  });

  it('las tarifas son un ItemList de Offer en USD', () => {
    const ld = tarifasAJsonLd(tarifas);
    valido(esquemaLista, ld);
    const oferta = (ld.itemListElement as { item: Record<string, unknown> }[])[0].item;
    expect(oferta['@type']).toBe('Offer');
    expect(oferta.priceCurrency).toBe('USD');
    expect(oferta.price).toBe('86.40');
  });

  it('el precio decimal sale de unidades menores', () => {
    expect(precioDecimal(38640)).toBe('386.40');
    expect(precioDecimal(5)).toBe('0.05');
  });
});

describe('FlightReservation', () => {
  it('es válida y no lleva datos personales', () => {
    const ld = ordenAFlightReservation(orden);
    valido(esquemaReserva, ld);
    expect(ld.reservationNumber).toBe('ORD-7K3M9PQ2XA');
    expect(ld.reservationId).toBe('ABC234');
    expect(ld.reservationStatus).toBe('https://schema.org/ReservationConfirmed');
    const texto = JSON.stringify(ld);
    for (const prohibido of ['David', 'Tapia', '0451234567890', 'david@mail.com', '+593999999999', 'VISA', '4242', 'underName', 'qr', 'v1.x.y.z']) {
      expect(texto).not.toContain(prohibido);
    }
  });

  it('mapea los estados de la orden', () => {
    const estado = (e: string) => ordenAFlightReservation({ ...orden, estado: e } as OrdenViewDto).reservationStatus;
    expect(estado('REEMBOLSADA')).toBe('https://schema.org/ReservationCancelled');
    expect(estado('FALLIDA_COMPENSADA')).toBe('https://schema.org/ReservationCancelled');
    expect(estado('PENDIENTE_PAGO')).toBe('https://schema.org/ReservationPending');
    expect(estado('DESCONOCIDO')).toBe('https://schema.org/ReservationPending');
  });

  it('sin PNR omite reservationId', () => {
    expect(ordenAFlightReservation({ ...orden, pnr: null } as OrdenViewDto)).not.toHaveProperty('reservationId');
  });
});

describe('HAL', () => {
  it('la búsqueda trae _links.self y los itinerarios embebidos con sus enlaces', () => {
    const hal = disponibilidadAHal(disponibilidad, '/api/v1/disponibilidad?origin=UIO');
    valido(esquemaHal, hal);
    expect((hal._links as { self: { href: string } }).self.href).toBe('/api/v1/disponibilidad?origin=UIO');
    const items = (hal._embedded as { itinerarios: { _links: { tarifas: { href: string } } }[] }).itinerarios;
    expect(items).toHaveLength(1);
    expect(items[0]._links.tarifas.href).toBe(`/api/v1/itinerarios/${ID}/tarifas`);
    expect(hal.mercado).toBe('ec');
  });

  it('las tarifas traen _links.self, el enlace a la búsqueda y las familias embebidas', () => {
    const hal = tarifasAHal(tarifas, `/api/v1/itinerarios/${ID}/tarifas?adt=1`);
    valido(esquemaHal, hal);
    const familias = (hal._embedded as { familias: { _links: unknown; codigo: string }[] }).familias;
    expect(familias[0].codigo).toBe('BASIC');
    valido(esquemaHal, familias[0]);
    expect((hal._links as Record<string, unknown>).itinerarios).toBeDefined();
  });

  it('la orden web trae _links.self y un enlace por acción', () => {
    const hal = ordenAHal(orden);
    valido(esquemaHal, hal);
    expect(hal._links.self.href).toBe('/api/v1/web/ordenes/ORD-7K3M9PQ2XA');
    expect(hal._links.cancelar).toEqual({ href: '/api/v1/bookings/b-1/cancel', method: 'POST' });
    expect(hal.numeroOrden).toBe('ORD-7K3M9PQ2XA');
  });
});

describe('responderNegociado', () => {
  const crear = () => {
    const cabeceras: Record<string, string> = {};
    return { res: { setHeader: (n: string, v: string) => void (cabeceras[n] = v) }, cabeceras };
  };

  it('json devuelve el mismo objeto y no toca cabeceras', () => {
    const { res, cabeceras } = crear();
    const cuerpo = { a: 1 };
    const r = responderNegociado('json', res, cuerpo, { ld: () => ({}), hal: () => ({}) });
    expect(r).toBe(cuerpo);
    expect(cabeceras).toEqual({});
  });

  it('ld y hal fijan su Content-Type', () => {
    const a = crear();
    responderNegociado('ld', a.res, {}, { ld: () => ({ x: 1 }), hal: () => ({}) });
    expect(a.cabeceras['Content-Type']).toBe('application/ld+json');
    const b = crear();
    responderNegociado('hal', b.res, {}, { ld: () => ({}), hal: () => ({ y: 1 }) });
    expect(b.cabeceras['Content-Type']).toBe('application/hal+json');
  });
});
