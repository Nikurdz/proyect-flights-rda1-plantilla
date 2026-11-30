import { ExecutionContext, HttpStatus } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { reiniciarLimiteAccesosDenegados } from '../common/acceso-denegado';
import { ProblemDetailsException } from '../common/problem-details.exception';
import { AccionTraza, setAccionSink } from '../common/traza-acciones';
import { PartnerAuthGuard } from '../v2/auth/partner-auth.guard';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';
import { AuthClaims, TokenService } from './token.service';

const contexto = (request: Record<string, unknown>) => ({ switchToHttp: () => ({ getRequest: () => request }), getHandler: () => undefined, getClass: () => undefined }) as unknown as ExecutionContext;
const peticion = (extra: Record<string, unknown> = {}) => ({ method: 'POST', path: '/api/v1/admin/vuelos', originalUrl: '/api/v1/admin/vuelos?x=1', headers: {}, ...extra });
const reflector = (value: unknown) => ({ getAllAndOverride: () => value }) as unknown as Reflector;
const tokens = (claims?: AuthClaims) =>
  ({
    verify: () => {
      if (!claims) throw new ProblemDetailsException(HttpStatus.UNAUTHORIZED, 'UNAUTHORIZED', 't', 'd');
      return { ...claims };
    },
  }) as unknown as TokenService;

describe('denied access audit in the guards', () => {
  let acciones: AccionTraza[];
  beforeEach(() => {
    acciones = [];
    reiniciarLimiteAccesosDenegados();
    setAccionSink((a) => acciones.push(a));
  });
  afterEach(() => setAccionSink(null));

  it('JwtAuthGuard records a missing and an invalid token, never the token itself', () => {
    const guard = new JwtAuthGuard(tokens(undefined));
    expect(() => guard.canActivate(contexto(peticion()))).toThrow(ProblemDetailsException);
    expect(() => guard.canActivate(contexto(peticion({ headers: { authorization: 'Bearer abc.def.ghi' } })))).toThrow(ProblemDetailsException);
    expect(acciones.map((a) => a.resumen)).toEqual(['http=401 POST /api/v1/admin/vuelos motivo=token_ausente', 'http=401 POST /api/v1/admin/vuelos motivo=token_invalido']);
    expect(JSON.stringify(acciones)).not.toContain('abc.def.ghi');
  });

  it('JwtAuthGuard records nothing for a valid token', () => {
    const guard = new JwtAuthGuard(tokens({ ownerId: 'c1', kind: 'customer', roles: [] }));
    expect(guard.canActivate(contexto(peticion({ headers: { authorization: 'Bearer ok' } })))).toBe(true);
    expect(acciones).toHaveLength(0);
  });

  it('RolesGuard records a 403 with the actor', () => {
    const guard = new RolesGuard(reflector(['ADMIN']));
    expect(() => guard.canActivate(contexto(peticion({ auth: { ownerId: 'c1', kind: 'customer', roles: ['CUSTOMER'] } })))).toThrow(ProblemDetailsException);
    expect(acciones[0]).toMatchObject({ tipo: 'acceso.denegado', actor: { id: 'c1', tipo: 'CUSTOMER' } });
    expect(acciones[0].resumen).toContain('http=403');
  });

  it('PartnerAuthGuard records 401 and 403 (insufficient scope)', () => {
    const sinToken = new PartnerAuthGuard(reflector(['flights:read']), tokens(undefined));
    expect(() => sinToken.canActivate(contexto(peticion()))).toThrow();
    const sinScope = new PartnerAuthGuard(reflector(['flights:read']), tokens({ ownerId: 'booking', kind: 'service', roles: [], scopes: [] }));
    expect(() => sinScope.canActivate(contexto(peticion({ headers: { authorization: 'Bearer ok' } })))).toThrow(ProblemDetailsException);
    expect(acciones.map((a) => a.resumen.split(' ').pop())).toEqual(['motivo=token_ausente', 'motivo=scope_insuficiente']);
    expect(acciones[1].actor).toMatchObject({ tipo: 'PARTNER' });
  });

  it('PartnerAuthGuard ignores X-User-Roles: a service token ends with no roles', () => {
    const guard = new PartnerAuthGuard(reflector(['flights:read']), tokens({ ownerId: 'booking', kind: 'service', roles: [], scopes: ['flights:read'] }));
    const request = peticion({ headers: { authorization: 'Bearer ok', 'x-user-roles': 'ADMIN', 'x-user-id': 'u1' } }) as Record<string, unknown>;
    expect(guard.canActivate(contexto(request))).toBe(true);
    expect((request.auth as AuthClaims).roles).toEqual([]);
    expect((request.auth as AuthClaims).ownerId).toBe('partner:booking:user:u1');
  });
});
