/**
 * ETL del catálogo de vuelos (semana 14).
 *
 *   npm run etl:catalogo              # lote: API pública + CSV legado -> etl-out/
 *   npm run etl:catalogo -- --cdc     # incremental: feed de eventos v2 -> actualiza etl-out/catalogo-consolidado.json
 *
 * Nunca toca la base de datos: la fuente A es `GET /api/v1/disponibilidad`, la B el CSV scripts/etl/fixtures/vuelos-legado.csv.
 * Variables: API_URL (http://localhost:3000), ETL_ROUTES ("UIO-GYE,UIO-LOH,..."), ETL_DAYS (3), ETL_OUT_DIR (etl-out),
 * ETL_LEGACY_CSV, y para --cdc PARTNER_CLIENT_ID / PARTNER_CLIENT_SECRET (+ ETL_USER_ID, por defecto "etl").
 */
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { todayEcuador } from '../../src/modules/vuelos/common/date.util';
import { Candidato, VueloCanonico } from '../../src/modules/vuelos/etl/canonico';
import { aplicarEventos, EventoFeed } from '../../src/modules/vuelos/etl/cdc';
import { consolidar } from '../../src/modules/vuelos/etl/consolidar';
import { expandirFechasRelativas, leerLegado } from '../../src/modules/vuelos/etl/csv';
import { itinerariosDeRespuesta, mapearApi, mapearLegado } from '../../src/modules/vuelos/etl/transformar';

const args = process.argv.slice(2);
const API_URL = (process.env.API_URL ?? 'http://localhost:3000').replace(/\/+$/, '');
const OUT = resolve(process.env.ETL_OUT_DIR ?? 'etl-out');
const LEGACY_CSV = resolve(process.env.ETL_LEGACY_CSV ?? join(__dirname, 'fixtures', 'vuelos-legado.csv'));
const DAYS = Math.max(1, Number(process.env.ETL_DAYS ?? 3));
const RUTAS = (process.env.ETL_ROUTES ?? 'UIO-GYE,GYE-UIO,UIO-CUE,UIO-LOH,GYE-LOH,BOG-MDE,UIO-BOG,GYE-SCY,UIO-MIA')
  .split(',')
  .map((r) => r.trim().toUpperCase().split('-'))
  .filter((p) => p.length === 2 && p[0] && p[1]);
const archivo = (nombre: string) => join(OUT, nombre);

const log = (m: string) => console.log(`[etl] ${m}`);
const escribirJson = (nombre: string, valor: unknown) => writeFileSync(archivo(nombre), `${JSON.stringify(valor, null, 2)}\n`, 'utf8');

async function extraerApi(): Promise<{ candidatos: Candidato[]; llamadas: number; fallidas: number }> {
  const candidatos: Candidato[] = [];
  let llamadas = 0;
  let fallidas = 0;
  const hoy = new Date(`${todayEcuador()}T00:00:00.000Z`).getTime();
  for (const [origin, destination] of RUTAS) {
    for (let d = 1; d <= DAYS; d++) {
      const outbound = new Date(hoy + d * 86_400_000).toISOString().slice(0, 10);
      llamadas++;
      try {
        const res = await fetch(`${API_URL}/api/v1/disponibilidad?${new URLSearchParams({ origin, destination, outbound, adt: '1', trip: 'OW' })}`, { signal: AbortSignal.timeout(15_000) });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        for (const it of itinerariosDeRespuesta(await res.json())) candidatos.push(mapearApi(it, candidatos.length + 1));
      } catch (error) {
        fallidas++;
        log(`aviso: ${origin}-${destination} ${outbound} falló (${(error as Error).message}); el lote sigue`);
      }
    }
  }
  return { candidatos, llamadas, fallidas };
}

async function lote(): Promise<void> {
  const inicio = Date.now();
  mkdirSync(OUT, { recursive: true });
  const api = await extraerApi();
  const csv = expandirFechasRelativas(readFileSync(LEGACY_CSV, 'utf8'), todayEcuador());
  const legado = leerLegado(csv).map(({ linea, fila }) => mapearLegado(fila, linea));
  log(`extraído: API ${api.candidatos.length} itinerarios (${api.fallidas}/${api.llamadas} llamadas fallidas), LEGADO ${legado.length} filas`);

  const r = consolidar([...api.candidatos, ...legado]);
  writeFileSync(archivo('dead-letter.jsonl'), r.deadLetter.map((d) => JSON.stringify(d)).join('\n') + (r.deadLetter.length ? '\n' : ''), 'utf8');
  escribirJson('catalogo-consolidado.json', { generadoEn: new Date().toISOString(), total: r.vuelos.length, vuelos: r.vuelos });
  escribirJson('resumen.json', {
    generadoEn: new Date().toISOString(),
    duracionMs: Date.now() - inicio,
    fuentes: r.porFuente,
    extraccionApi: { llamadas: api.llamadas, fallidas: api.fallidas },
    reglas: r.porRegla,
    consolidados: r.vuelos.length,
    deadLetter: r.deadLetter.length,
  });
  log(`consolidados ${r.vuelos.length}, dead-letter ${r.deadLetter.length}, reglas ${JSON.stringify(r.porRegla)} -> ${OUT}`);
}

async function token(id: string, secret: string): Promise<string> {
  const res = await fetch(`${API_URL}/api/v2/oauth2/token`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'client_credentials', client_id: id, client_secret: secret, scope: 'flights:read' }),
    signal: AbortSignal.timeout(15_000),
  });
  if (!res.ok) throw new Error(`el token respondió ${res.status}`);
  return ((await res.json()) as { access_token: string }).access_token;
}

async function cdc(): Promise<void> {
  const id = process.env.PARTNER_CLIENT_ID;
  const secret = process.env.PARTNER_CLIENT_SECRET;
  if (!id || !secret) {
    log('CDC omitido: faltan PARTNER_CLIENT_ID / PARTNER_CLIENT_SECRET (credenciales OAuth2 client_credentials). El lote no los necesita.');
    return;
  }
  if (!existsSync(archivo('catalogo-consolidado.json'))) {
    log('CDC omitido: no hay etl-out/catalogo-consolidado.json; corra primero el lote.');
    return;
  }
  const tienda = JSON.parse(readFileSync(archivo('catalogo-consolidado.json'), 'utf8')) as { vuelos: VueloCanonico[] } & Record<string, unknown>;
  let cursor: string | null = existsSync(archivo('checkpoint.json')) ? ((JSON.parse(readFileSync(archivo('checkpoint.json'), 'utf8')) as { next_after?: string | null }).next_after ?? null) : null;
  const headers = { Authorization: `Bearer ${await token(id, secret)}`, 'X-User-Id': process.env.ETL_USER_ID ?? 'etl' };
  let vuelos = tienda.vuelos;
  let paginas = 0;
  let aplicados = 0;
  for (;;) {
    const res = await fetch(`${API_URL}/api/v2/vuelos/eventos?${new URLSearchParams({ limit: '100', ...(cursor ? { after: cursor } : {}) })}`, { headers, signal: AbortSignal.timeout(15_000) });
    if (!res.ok) throw new Error(`el feed respondió ${res.status}; el checkpoint no avanza`);
    const pagina = (await res.json()) as { events: EventoFeed[]; metadata: { next_after: string | null } };
    if (!pagina.events.length) break;
    const r = aplicarEventos(vuelos, pagina.events);
    r.bitacora.forEach((l) => log(l));
    vuelos = r.vuelos;
    aplicados += r.aplicados;
    cursor = pagina.metadata.next_after;
    paginas++;
    // Tienda y checkpoint se guardan juntos por página: si el proceso cae, el cursor nunca va por delante de los datos.
    escribirJson('catalogo-consolidado.json', { ...tienda, actualizadoEn: new Date().toISOString(), total: vuelos.length, vuelos });
    escribirJson('checkpoint.json', { next_after: cursor, actualizadoEn: new Date().toISOString() });
    if (pagina.events.length < 100) break;
  }
  log(`CDC: ${paginas} página(s), ${aplicados} evento(s) aplicados, cursor ${cursor ?? '(inicio)'}`);
}

async function main(): Promise<void> {
  if (args.includes('--cdc')) await cdc();
  else await lote();
}

main().catch((error: unknown) => {
  console.error('[etl] error:', (error as Error).message);
  process.exit(1);
});

