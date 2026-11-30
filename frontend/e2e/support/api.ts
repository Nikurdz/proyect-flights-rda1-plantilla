import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import type { Page, Route } from '@playwright/test';

const dir = path.dirname(fileURLToPath(import.meta.url));

/** Lee un fixture de e2e/fixtures y devuelve una copia nueva (cada prueba puede modificarla). */
export function fixture<T = Record<string, unknown>>(name: string): T {
  return JSON.parse(readFileSync(path.join(dir, '..', 'fixtures', name), 'utf8')) as T;
}

const base64url = (value: unknown) => Buffer.from(JSON.stringify(value)).toString('base64url');

/** JWT sin firma real: la SPA solo lee el payload para decidir qué mostrar (la API es la que autoriza). */
export function fakeToken(claims: Record<string, unknown> = {}): string {
  const payload = {
    sub: 'guest:e2e',
    kind: 'guest',
    roles: [],
    iss: 'vuelos-identity',
    exp: Math.floor(Date.now() / 1000) + 3600,
    ...claims,
  };
  return `${base64url({ alg: 'HS256', typ: 'JWT' })}.${base64url(payload)}.firma-e2e`;
}

const json = (route: Route, body: unknown, status = 200) =>
  route.fulfill({ status, contentType: 'application/json', body: JSON.stringify(body) });

const problem = (route: Route, status: number, code: string, detail: string) =>
  route.fulfill({
    status,
    contentType: 'application/problem+json',
    body: JSON.stringify({ type: 'about:blank', title: code, status, code, detail }),
  });

export interface ApiCalls {
  /** "METHOD /ruta" de cada llamada a la API, en orden, para comprobar lo que hizo la SPA. */
  log: string[];
  bodies: Record<string, unknown[]>;
}

/**
 * Sustituye la API completa (`/api/v1/**`) por respuestas de los fixtures: estas pruebas corren sin backend.
 * Una ruta sin simular responde 404 y queda en `calls.log`, para que un cambio de la app no pase en silencio.
 */
export async function mockApi(page: Page): Promise<ApiCalls> {
  const calls: ApiCalls = { log: [], bodies: {} };

  await page.route('**/api/v1/**', async (route) => {
    const request = route.request();
    const url = new URL(request.url());
    const pathname = url.pathname.replace(/^.*\/api\/v1/, '');
    const method = request.method();
    calls.log.push(`${method} ${pathname}`);
    const body = request.postData();
    if (body) (calls.bodies[`${method} ${pathname}`] ??= []).push(JSON.parse(body));

    const offerId = fixture<{ ofertaId: string }>('oferta.json').ofertaId;
    const offer = () => ({
      ...fixture('oferta.json'),
      venceEn: new Date(Date.now() + 15 * 60_000).toISOString(),
    });

    if (method === 'GET' && pathname === '/localidades') return json(route, fixture('localidades.json'));
    if (method === 'GET' && pathname === '/disponibilidad') return json(route, fixture('disponibilidad.json'));
    if (method === 'GET' && /^\/itinerarios\/[^/]+\/tarifas$/.test(pathname)) return json(route, fixture('tarifas.json'));
    if (method === 'GET' && pathname === '/mercados/ec') return json(route, fixture('mercado.json'));
    if (method === 'POST' && pathname === '/auth/invitado') {
      return json(route, { accessToken: fakeToken(), tokenType: 'Bearer', expiresIn: 3600 });
    }
    if (method === 'POST' && pathname === '/ofertas') return json(route, offer(), 201);
    if (method === 'GET' && pathname === `/ofertas/${offerId}`) return json(route, offer());
    if (method === 'GET' && pathname === `/ofertas/${offerId}/asientos`) return json(route, fixture('mapa-asientos.json'));
    if (method === 'GET' && pathname === `/ofertas/${offerId}/medios-pago`) {
      return json(route, [{ tipo: 'TARJETA', marcas: ['VISA', 'MASTERCARD', 'AMEX', 'DINERS'], cuotasPermitidas: [1] }]);
    }
    if (method === 'PUT' && pathname === `/ofertas/${offerId}/pasajeros`) {
      return json(route, { ...offer(), faltantes: ['FACTURACION', 'CONDICIONES'] });
    }
    if (method === 'PUT' && pathname === `/ofertas/${offerId}/facturacion`) {
      return json(route, { ...offer(), faltantes: ['CONDICIONES'] });
    }
    if (method === 'POST' && pathname === `/ofertas/${offerId}/condiciones`) return json(route, { ...offer(), faltantes: [] });
    if (method === 'POST' && pathname === `/ofertas/${offerId}/revalidacion`) {
      const price = { moneda: 'USD', monto: '86.00' };
      return json(route, { vigente: true, cambioDePrecio: false, precioAnterior: price, precioNuevo: price, venceEn: offer().venceEn });
    }
    if (method === 'POST' && pathname === `/ofertas/${offerId}/compra`) {
      if (!request.headers()['idempotency-key']) return problem(route, 400, 'IDEMPOTENCY_KEY_REQUIRED', 'Falta Idempotency-Key.');
      return json(route, fixture('orden.json'), 201);
    }

    return problem(route, 404, 'NOT_FOUND', `E2E sin simular: ${method} ${pathname}`);
  });

  return calls;
}
