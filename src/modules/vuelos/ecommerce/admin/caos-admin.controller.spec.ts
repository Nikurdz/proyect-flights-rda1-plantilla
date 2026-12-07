import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import * as request from 'supertest';
import { JwtAuthGuard } from '../../auth/jwt-auth.guard';
import { RolesGuard } from '../../auth/roles.guard';
import { AuthClaims, TokenService } from '../../auth/token.service';
import { configurarCaos } from '../../common/caos';
import { ProblemDetailsException } from '../../common/problem-details.exception';
import { VUELOS_CONFIG } from '../../common/vuelos-config';
import { CaosAdminController } from './caos-admin.controller';

const CLAIMS: Record<string, AuthClaims> = {
  admin: { ownerId: 'a', kind: 'customer', roles: ['CUSTOMER', 'ADMIN'] },
  customer: { ownerId: 'c', kind: 'customer', roles: ['CUSTOMER'] },
};

describe('CaosAdminController', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const tokens = {
      verify: (token: string) => {
        const claims = CLAIMS[token];
        if (!claims) throw new ProblemDetailsException(401, 'UNAUTHORIZED', 'Invalid token', 'bad');
        return claims;
      },
    };
    const module = await Test.createTestingModule({
      controllers: [CaosAdminController],
      providers: [JwtAuthGuard, RolesGuard, { provide: TokenService, useValue: tokens }, { provide: VUELOS_CONFIG, useValue: { nodeId: 'NODE_TEST' } }],
    }).compile();
    app = module.createNestApplication();
    await app.init();
  });
  afterAll(() => app.close());
  afterEach(() => configurarCaos(undefined));

  it.each(['estado', 'flaky'])('GET /admin/caos/%s answers 401 anonymous and 403 to a customer', async (ruta) => {
    await request(app.getHttpServer()).get(`/admin/caos/${ruta}`).expect(401);
    await request(app.getHttpServer()).get(`/admin/caos/${ruta}`).set('Authorization', 'Bearer customer').expect(403);
  });

  it('flaky answers 404 while chaos is off', async () => {
    await request(app.getHttpServer()).get('/admin/caos/flaky').set('Authorization', 'Bearer admin').expect(404);
  });

  it('flaky fails with 500 at the configured rate and answers 200 otherwise', async () => {
    configurarCaos({ enabled: true, failRate: 1, latencyMs: 0, targets: [] });
    await request(app.getHttpServer()).get('/admin/caos/flaky').set('Authorization', 'Bearer admin').expect(500);
    configurarCaos({ enabled: true, failRate: 0, latencyMs: 0, targets: [] });
    await request(app.getHttpServer()).get('/admin/caos/flaky').set('Authorization', 'Bearer admin').expect(200);
  });

  it('estado shows the configuration, the circuits and the bulkheads to an ADMIN', async () => {
    configurarCaos({ enabled: true, failRate: 0.5, latencyMs: 10, targets: ['booking-stock'] });
    const response = await request(app.getHttpServer()).get('/admin/caos/estado').set('Authorization', 'Bearer admin').expect(200);
    expect(response.body.caos).toMatchObject({ habilitado: true, tasaFallo: 0.5, latenciaMs: 10, destinos: ['booking-stock'] });
    expect(Array.isArray(response.body.circuitos)).toBe(true);
    expect(Array.isArray(response.body.bulkheads)).toBe(true);
  });
});
