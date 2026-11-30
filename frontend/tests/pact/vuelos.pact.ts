import path from 'node:path';
import { MatchersV3, PactV3 } from '@pact-foundation/pact';
import { describe, expect, it } from 'vitest';
import { apiClient } from '../../src/api/client';
import type { DisponibilidadViewDto, LocalidadViewDto, TokenViewDto } from '../../src/api/types';

/**
 * Consumer contract of the web frontend against the Vuelos API. Each interaction lists only the fields the
 * screens really read (see src/api/endpoints/catalog.ts and auth.ts); anything else the API returns is ignored.
 * The pact is written to contracts/pact/ and verified by src/modules/vuelos/testing/pact-provider.integration.spec.ts.
 */
const { like, eachLike, regex, integer, boolean } = MatchersV3;

const provider = new PactV3({
  consumer: 'vuelos-frontend',
  provider: 'vuelos-api',
  dir: path.resolve(__dirname, '..', '..', '..', 'contracts', 'pact'),
  logLevel: 'warn',
});

const JSON_CT = regex('application/json.*', 'application/json; charset=utf-8');
const ISO_INSTANT = String.raw`^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$`;
// The provider test moves this date to a day that has seeded flights (requestFilter), so the pact never goes stale.
export const PACT_OUTBOUND_DATE = '2030-01-15';

describe('Pact: vuelos-frontend → vuelos-api', () => {
  it('GET /api/v1/localidades?q= suggests airports', async () => {
    provider
      .given('el catalogo de aeropuertos esta sembrado')
      .uponReceiving('una busqueda de aeropuertos por texto')
      .withRequest({ method: 'GET', path: '/api/v1/localidades', query: { q: 'quito' }, headers: { Accept: 'application/json' } })
      .willRespondWith({
        status: 200,
        headers: { 'Content-Type': JSON_CT },
        body: eachLike({
          iata: like('UIO'),
          ciudad: like('Quito'),
          nombre: like('Mariscal Sucre'),
          pais: like('EC'),
          paisNombre: like('Ecuador'),
          zonaHoraria: like('America/Guayaquil'),
        }),
      });

    await provider.executeTest(async (mock) => {
      const result = await apiClient<LocalidadViewDto[]>(`${mock.url}/api/v1/localidades?q=quito`, { skipAuth: true });
      expect(result[0].iata).toBe('UIO');
    });
  });

  it('POST /api/v1/auth/invitado starts a guest session', async () => {
    provider
      .given('la plataforma admite sesiones de invitado')
      .uponReceiving('la creacion de una sesion de invitado')
      .withRequest({ method: 'POST', path: '/api/v1/auth/invitado', headers: { Accept: 'application/json' } })
      .willRespondWith({
        status: 201,
        headers: { 'Content-Type': JSON_CT },
        body: { accessToken: like('eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJndWVzdDoxIn0.firma'), tokenType: like('Bearer'), expiresIn: integer(3600) },
      });

    await provider.executeTest(async (mock) => {
      const token = await apiClient<TokenViewDto>(`${mock.url}/api/v1/auth/invitado`, { method: 'POST', skipAuth: true });
      expect(token.accessToken).toBeTruthy();
    });
  });

  it('GET /api/v1/disponibilidad lists the flights of a search', async () => {
    provider
      .given('hay vuelos directos BOG-MDE en la fecha buscada')
      .uponReceiving('una busqueda de disponibilidad solo ida')
      .withRequest({
        method: 'GET',
        path: '/api/v1/disponibilidad',
        query: { origin: 'BOG', destination: 'MDE', outbound: PACT_OUTBOUND_DATE, adt: '1', chd: '0', inf: '0', trip: 'OW', cabin: 'ECONOMY' },
        headers: { Accept: 'application/json' },
      })
      .willRespondWith({
        status: 200,
        headers: { 'Content-Type': JSON_CT },
        body: {
          mercado: like('ec'),
          moneda: like('USD'),
          sinDisponibilidad: boolean(false),
          trayectos: eachLike({
            sentido: regex('^(IDA|VUELTA)$', 'IDA'),
            fecha: like(PACT_OUTBOUND_DATE),
            itinerarios: eachLike({
              itinerarioId: like('7f0f7b1e-3c6c-4b0e-9d54-2f6a4c1a0a11'),
              numeroVuelo: like('AV130'),
              operador: { codigo: like('AV'), nombre: like('Avianca') },
              origen: { iata: like('BOG'), ciudad: like('Bogota'), nombre: like('El Dorado') },
              destino: { iata: like('MDE'), ciudad: like('Medellin'), nombre: like('Jose Maria Cordova') },
              salida: regex(ISO_INSTANT, '2030-01-15T12:00:00.000Z'),
              llegada: regex(ISO_INSTANT, '2030-01-15T12:55:00.000Z'),
              duracionMinutos: integer(55),
              escalas: integer(0),
              precioDesde: { moneda: like('USD'), monto: regex(String.raw`^\d+\.\d{2}$`, '88.00') },
              familiaDesde: like('BASIC'),
              agotado: boolean(false),
            }),
          }),
        },
      });

    await provider.executeTest(async (mock) => {
      const query = 'origin=BOG&destination=MDE&outbound=' + PACT_OUTBOUND_DATE + '&adt=1&chd=0&inf=0&trip=OW&cabin=ECONOMY';
      const result = await apiClient<DisponibilidadViewDto>(`${mock.url}/api/v1/disponibilidad?${query}`, { skipAuth: true });
      expect(result.trayectos[0].itinerarios[0].origen).toMatchObject({ iata: 'BOG' });
    });
  });
});
