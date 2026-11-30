import { join } from 'node:path';
import { AddressInfo } from 'node:net';
import { Verifier } from '@pact-foundation/pact';
import { seedEcommerce } from '../ecommerce/seed/ecommerce.seed';
import { seedFlights } from '../seed/flights.seed';
import { IntegrationApp, createIntegrationApp, describeIntegration } from './integration-app';

jest.setTimeout(300_000);

const PACT_FILE = join(__dirname, '..', '..', '..', '..', 'contracts', 'pact', 'vuelos-frontend-vuelos-api.json');
/** The date the consumer pact uses (frontend/tests/pact/vuelos.pact.ts); it is moved to a day with seeded flights. */
const PACT_OUTBOUND_DATE = '2030-01-15';
const dayAhead = (days: number): string => new Date(Date.now() + days * 86_400_000).toISOString().slice(0, 10);

/**
 * Provider side of the consumer-driven contract: the real VuelosModule against Postgres must satisfy what the
 * frontend declared in contracts/pact/. Run the consumer first (`cd frontend && npm run test:pact`) to regenerate it.
 */
describeIntegration('Pact provider verification: vuelos-api honours the vuelos-frontend contract', () => {
  let ctx: IntegrationApp;
  let seeded: Promise<void> | null = null;

  beforeAll(async () => {
    ctx = await createIntegrationApp();
  });

  afterAll(async () => {
    await ctx?.close();
  });

  /** Seeds once, on the first state that needs data (flights, airports, markets). */
  const seedOnce = async (): Promise<void> => {
    seeded ??= (async () => {
      await seedFlights(ctx.dataSource);
      await seedEcommerce(ctx.dataSource, { correo: 'admin@example.com', contrasena: 'AdminPass-12345' });
    })();
    await seeded;
  };

  it('verifies the pact', async () => {
    const port = (ctx.app.getHttpServer().address() as AddressInfo).port;
    await new Verifier({
      provider: 'vuelos-api',
      providerBaseUrl: `http://127.0.0.1:${port}`,
      pactUrls: [PACT_FILE],
      logLevel: 'warn',
      stateHandlers: {
        'el catalogo de aeropuertos esta sembrado': seedOnce,
        'la plataforma admite sesiones de invitado': seedOnce,
        'hay vuelos directos BOG-MDE en la fecha buscada': seedOnce,
      },
      // Flights are seeded on a rolling horizon, so the fixed date of the pact is moved to a day inside it.
      requestFilter: (req, _res, next) => {
        req.url = req.url.replace(`outbound=${PACT_OUTBOUND_DATE}`, `outbound=${dayAhead(3)}`);
        next();
      },
    }).verifyProvider();
  });
});
