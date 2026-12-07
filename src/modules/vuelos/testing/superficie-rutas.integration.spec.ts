import { RequestMethod } from '@nestjs/common';
import { GUARDS_METADATA, METHOD_METADATA, PATH_METADATA, VERSION_METADATA } from '@nestjs/common/constants';
import { ModulesContainer } from '@nestjs/core';
import { IntegrationApp, createIntegrationApp, describeIntegration } from './integration-app';

jest.setTimeout(120_000);

/**
 * Route surface audit (RDA3, week 16). It walks every controller of the booted VuelosModule and fails when
 *   - a write route (POST/PUT/PATCH/DELETE) has no authentication guard and is not in PUBLICAS, or
 *   - any route path contains `debug`.
 * A guard counts when it is JwtAuthGuard (the verified Bearer token; RolesGuard only narrows it), or PartnerAuthGuard
 * (OAuth2 client_credentials token of a partner). The inventory is printed so a reviewer can read the whole surface.
 */
const GUARDS_DE_AUTENTICACION = new Set(['JwtAuthGuard', 'PartnerAuthGuard']);

/**
 * Write routes that are public ON PURPOSE. Each entry says why; adding one needs a justification.
 * Keys are `METHOD /path` as registered (global prefix `api`, URI version included).
 */
const PUBLICAS: Record<string, string> = {
  'POST /api/v1/auth/login': 'sign-in: credentials in the body, rate limited',
  'POST /api/v1/auth/invitado': 'guest session: issues a short-lived `guest:<id>` token',
  'POST /api/v1/auth/verificar-correo': 'e-mail confirmation: the single-use token received by mail is the proof (rate limited by IP)',
  'POST /api/v1/search': 'flight search of the GDS contract: a POST that only reads, public like the catalogue',
  'POST /api/v1/clientes': 'customer sign-up is public',
  'POST /api/v2/oauth2/token': 'OAuth2 client_credentials: the client secret in the body IS the credential',
  'POST /api/v2/vuelos/webhooks/booking': "Booking's CloudEvents: authenticated inside the handler by an HMAC of the raw body (BOOKING_WEBHOOK_SECRET)",
};

/** Public routes of lookups that are writes only by HTTP convention (a POST that reads); each is gated by its own proof of possession. */
const PUBLICAS_PATRON: Array<[RegExp, string]> = [];

interface Ruta {
  clave: string;
  metodo: string;
  ruta: string;
  controlador: string;
  guards: string[];
}

const METODOS = ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'ALL', 'OPTIONS', 'HEAD'];
const ESCRITURA = new Set(['POST', 'PUT', 'PATCH', 'DELETE']);

const nombresDe = (guards: unknown): string[] => ((guards as unknown[]) ?? []).map((g) => (typeof g === 'function' ? g.name : ((g as object)?.constructor?.name ?? String(g))));

const trozos = (valor: unknown): string[] => (Array.isArray(valor) ? (valor as string[]) : [(valor as string) ?? '']);
const unir = (...partes: string[]): string => '/' + partes.map((p) => p.replace(/^\/+|\/+$/g, '')).filter(Boolean).join('/');

function inventario(ctx: IntegrationApp): Ruta[] {
  const rutas: Ruta[] = [];
  const modulos = ctx.app.get(ModulesContainer);
  const vistos = new Set<unknown>();
  for (const modulo of modulos.values()) {
    for (const wrapper of modulo.controllers.values()) {
      const clase = wrapper.metatype as (new (...a: never[]) => object) | null;
      if (!clase || vistos.has(clase)) continue;
      vistos.add(clase);
      const rutaClase = trozos(Reflect.getMetadata(PATH_METADATA, clase));
      const versionClase = Reflect.getMetadata(VERSION_METADATA, clase) as string | string[] | undefined;
      const guardsClase = nombresDe(Reflect.getMetadata(GUARDS_METADATA, clase));
      const proto = clase.prototype as Record<string, unknown>;
      for (const nombre of Object.getOwnPropertyNames(proto)) {
        const handler = proto[nombre];
        if (typeof handler !== 'function' || nombre === 'constructor') continue;
        const metodo = Reflect.getMetadata(METHOD_METADATA, handler) as RequestMethod | undefined;
        if (metodo === undefined) continue;
        const rutaMetodo = trozos(Reflect.getMetadata(PATH_METADATA, handler));
        const version = (Reflect.getMetadata(VERSION_METADATA, handler) as string | string[] | undefined) ?? versionClase ?? '1';
        const guards = [...guardsClase, ...nombresDe(Reflect.getMetadata(GUARDS_METADATA, handler))];
        for (const v of Array.isArray(version) ? version : [version]) {
          for (const base of rutaClase) {
            for (const sub of rutaMetodo) {
              const ruta = unir('api', `v${String(v)}`, base, sub);
              const m = METODOS[metodo] ?? String(metodo);
              rutas.push({ clave: `${m} ${ruta}`, metodo: m, ruta, controlador: clase.name, guards });
            }
          }
        }
      }
    }
  }
  return rutas.sort((a, b) => a.clave.localeCompare(b.clave));
}

describeIntegration('Route surface audit', () => {
  let ctx: IntegrationApp;
  let rutas: Ruta[];

  beforeAll(async () => {
    ctx = await createIntegrationApp();
    rutas = inventario(ctx);
  });

  afterAll(async () => {
    await ctx?.close();
  });

  it('prints the inventory of registered routes', () => {
    expect(rutas.length).toBeGreaterThan(100);
    const resumen = {
      total: rutas.length,
      escritura: rutas.filter((r) => ESCRITURA.has(r.metodo)).length,
      conAutenticacion: rutas.filter((r) => r.guards.some((g) => GUARDS_DE_AUTENTICACION.has(g))).length,
      publicasDeclaradas: rutas.filter((r) => ESCRITURA.has(r.metodo) && r.clave in PUBLICAS).length,
    };
    console.log(`Route surface: ${JSON.stringify(resumen)}\n` + rutas.map((r) => `${r.clave.padEnd(80)} ${r.guards.join('+') || '-'}`).join('\n'));
  });

  it('has no route path with "debug"', () => {
    expect(rutas.filter((r) => /debug/i.test(r.ruta)).map((r) => r.clave)).toEqual([]);
  });

  it('protects every POST/PUT/PATCH/DELETE route with an authentication guard unless it is in the public allowlist', () => {
    const sinGuard = rutas
      .filter((r) => ESCRITURA.has(r.metodo))
      .filter((r) => !r.guards.some((g) => GUARDS_DE_AUTENTICACION.has(g)))
      .filter((r) => !(r.clave in PUBLICAS) && !PUBLICAS_PATRON.some(([patron]) => patron.test(r.clave)));
    expect(sinGuard.map((r) => `${r.clave} (${r.controlador})`)).toEqual([]);
  });

  it('does not keep allowlist entries for routes that no longer exist', () => {
    const existentes = new Set(rutas.map((r) => r.clave));
    expect(Object.keys(PUBLICAS).filter((k) => !existentes.has(k))).toEqual([]);
  });
});
