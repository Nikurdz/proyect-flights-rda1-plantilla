import { ConfigService } from '@nestjs/config';
import { HttpStatus } from '@nestjs/common';
import { reiniciarLimiteAccesosDenegados } from '../../common/acceso-denegado';
import { ProblemDetailsException } from '../../common/problem-details.exception';
import { AccionTraza, setAccionSink } from '../../common/traza-acciones';
import { AuthClaims, TokenService } from '../../auth/token.service';
import { MetricsController } from './metrics.controller';

const TOKEN = 'scrape-token-with-24-chars!!';

function crear(metricsToken: string | undefined, claims?: AuthClaims) {
  const config = { get: (k: string) => (k === 'METRICS_TOKEN' ? metricsToken : undefined) } as unknown as ConfigService;
  const tokens = {
    verify: () => {
      if (!claims) throw new ProblemDetailsException(HttpStatus.UNAUTHORIZED, 'UNAUTHORIZED', 't', 'd');
      return claims;
    },
  } as unknown as TokenService;
  return new MetricsController(config, tokens);
}

async function llamar(controller: MetricsController, authorization?: string) {
  const request = { method: 'GET', path: '/api/v1/metrics', originalUrl: '/api/v1/metrics', headers: authorization ? { authorization } : {} };
  const cabeceras: Record<string, string> = {};
  let cuerpo = '';
  const response = { setHeader: (k: string, v: string) => (cabeceras[k] = v), send: (b: string) => (cuerpo = b) };
  await controller.metricas(request as never, response as never);
  return { cabeceras, cuerpo };
}

describe('MetricsController', () => {
  let acciones: AccionTraza[];
  beforeEach(() => {
    acciones = [];
    reiniciarLimiteAccesosDenegados();
    setAccionSink((a) => acciones.push(a));
  });
  afterEach(() => setAccionSink(null));

  it('serves Prometheus text with the right METRICS_TOKEN', async () => {
    const { cabeceras, cuerpo } = await llamar(crear(TOKEN), `Bearer ${TOKEN}`);
    expect(cabeceras['Content-Type']).toContain('text/plain');
    expect(cuerpo).toContain('# TYPE vuelos_http_requests_total counter');
  });

  it('answers 401 without a token, with a wrong one or with a token of another length', async () => {
    const c = crear(TOKEN);
    for (const auth of [undefined, `Bearer ${TOKEN}x`, 'Bearer corto', `Basic ${TOKEN}`]) {
      await expect(llamar(c, auth)).rejects.toMatchObject({ status: 401 });
    }
    expect(acciones.every((a) => a.tipo === 'acceso.denegado')).toBe(true);
    expect(JSON.stringify(acciones)).not.toContain(TOKEN);
  });

  it('with METRICS_TOKEN set, an ADMIN JWT is not enough', async () => {
    await expect(llamar(crear(TOKEN, { ownerId: 'a', kind: 'customer', roles: ['ADMIN'] }), 'Bearer jwt')).rejects.toMatchObject({ status: 401 });
  });

  it('without METRICS_TOKEN only an ADMIN access token is accepted', async () => {
    const admin = crear(undefined, { ownerId: 'a', kind: 'customer', roles: ['ADMIN'] });
    expect((await llamar(admin, 'Bearer jwt')).cuerpo).toContain('vuelos_');
    await expect(llamar(crear(undefined, { ownerId: 'c', kind: 'customer', roles: ['CUSTOMER'] }), 'Bearer jwt')).rejects.toMatchObject({ status: 401 });
    await expect(llamar(crear(undefined), 'Bearer basura')).rejects.toMatchObject({ status: 401 });
    await expect(llamar(crear(undefined))).rejects.toBeInstanceOf(ProblemDetailsException);
  });
});
