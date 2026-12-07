/**
 * RDA3 week 13: the same use case through two paths, measured from the client.
 *   DIRECTO  GET  /api/v1/flights/{flightNumber}/status                (REST handler -> FlightStatusService)
 *   ESB      POST /graphql { estadoVuelo(flightNumber, date) }         (gateway -> EsbRouter `vuelos.estado` -> FlightStatusService)
 * Both end in the same service, so the difference is what the bus and GraphQL add. N sequential calls each (after a
 * warm-up), p50/p95/mean as a Markdown table on stdout (progress goes to stderr).
 *
 *   npm run comparar:esb
 *   API_URL=https://... N=100 FLIGHT_NUMBER=LA800 FLIGHT_DATE=2026-12-20 npm run comparar:esb
 *
 * Env: API_URL (default http://localhost:3000), N (default 50), FLIGHT_NUMBER + FLIGHT_DATE (YYYY-MM-DD, UTC day of
 * departure; otherwise a seeded flight is found with GET /api/v1/disponibilidad), ORIGIN/DESTINATION (default UIO/GYE).
 * Read-only: it only queries public routes.
 */
const API_URL = (process.env.API_URL || 'http://localhost:3000').replace(/\/$/, '');
const N = Math.max(1, Number(process.env.N) || 50);
const WARMUP = 3;

interface Vuelo {
  flightNumber: string;
  date: string;
}

const log = (texto: string): void => {
  process.stderr.write(`${texto}\n`);
};

/** A seeded flight: from the environment, or the first one the public catalogue returns in the next days. */
async function encontrarVuelo(): Promise<Vuelo> {
  if (process.env.FLIGHT_NUMBER) {
    return { flightNumber: process.env.FLIGHT_NUMBER, date: process.env.FLIGHT_DATE || '' };
  }
  const origen = process.env.ORIGIN || 'UIO';
  const destino = process.env.DESTINATION || 'GYE';
  for (let dias = 1; dias <= 10; dias++) {
    const fecha = new Date(Date.now() + dias * 86_400_000).toISOString().slice(0, 10);
    const res = await fetch(`${API_URL}/api/v1/disponibilidad?origin=${origen}&destination=${destino}&outbound=${fecha}&trip=OW`);
    if (!res.ok) continue;
    const cuerpo = (await res.json()) as { trayectos?: { itinerarios: { numeroVuelo: string; salida: string }[] }[] };
    const it = cuerpo.trayectos?.[0]?.itinerarios?.[0];
    if (it) return { flightNumber: it.numeroVuelo, date: it.salida.slice(0, 10) };
  }
  throw new Error(`No flight found for ${origen}-${destino} in the next 10 days: seed the database or set FLIGHT_NUMBER/FLIGHT_DATE.`);
}

async function directo(v: Vuelo): Promise<void> {
  const consulta = v.date ? `?date=${v.date}` : '';
  const res = await fetch(`${API_URL}/api/v1/flights/${v.flightNumber}/status${consulta}`);
  if (!res.ok) throw new Error(`DIRECTO answered ${res.status}`);
  await res.json();
}

async function esb(v: Vuelo): Promise<void> {
  const res = await fetch(`${API_URL}/graphql`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      query: 'query($n: String!, $d: String) { estadoVuelo(flightNumber: $n, date: $d) { flightNumber date status delayMinutes departure { iataCode scheduledAt } arrival { iataCode scheduledAt } } }',
      variables: { n: v.flightNumber, d: v.date || null },
    }),
  });
  const cuerpo = (await res.json()) as { errors?: { message: string }[] };
  if (!res.ok || cuerpo.errors?.length) throw new Error(`ESB failed: ${res.status} ${cuerpo.errors?.[0]?.message ?? ''}`);
}

interface Resumen {
  nombre: string;
  n: number;
  p50: number;
  p95: number;
  media: number;
  max: number;
}

const percentil = (ordenado: number[], p: number): number => ordenado[Math.min(ordenado.length - 1, Math.max(0, Math.ceil((p / 100) * ordenado.length) - 1))];

async function medir(nombre: string, llamada: () => Promise<void>): Promise<Resumen> {
  for (let i = 0; i < WARMUP; i++) await llamada();
  const tiempos: number[] = [];
  for (let i = 0; i < N; i++) {
    const inicio = performance.now();
    await llamada();
    tiempos.push(performance.now() - inicio);
  }
  const ordenado = [...tiempos].sort((a, b) => a - b);
  return { nombre, n: N, p50: percentil(ordenado, 50), p95: percentil(ordenado, 95), media: tiempos.reduce((a, b) => a + b, 0) / tiempos.length, max: ordenado[ordenado.length - 1] };
}

async function main(): Promise<void> {
  const vuelo = await encontrarVuelo();
  log(`API ${API_URL}, vuelo ${vuelo.flightNumber} ${vuelo.date || '(próximo)'}, N=${N} (+${WARMUP} de calentamiento por flujo)`);
  const directoR = await medir('DIRECTO (REST v1)', () => directo(vuelo));
  const esbR = await medir('ESB (GraphQL → vuelos.estado)', () => esb(vuelo));

  const f = (x: number): string => x.toFixed(1);
  const filas = [directoR, esbR].map((r) => `| ${r.nombre} | ${r.n} | ${f(r.p50)} | ${f(r.p95)} | ${f(r.media)} | ${f(r.max)} |`);
  const sobrecosto = esbR.p50 - directoR.p50;
  const lineas = [
    `Estado de vuelo ${vuelo.flightNumber} ${vuelo.date}, ${API_URL}, ${new Date().toISOString()}`,
    '',
    '| Flujo | N | p50 (ms) | p95 (ms) | media (ms) | máx (ms) |',
    '|---|---|---|---|---|---|',
    ...filas,
    '',
    `Sobrecosto del ESB sobre el directo: ${f(sobrecosto)} ms en p50 (${directoR.p50 > 0 ? f((sobrecosto / directoR.p50) * 100) : '—'} %), ${f(esbR.p95 - directoR.p95)} ms en p95.`,
    'Los tiempos incluyen red del cliente, serialización y, en el ESB, el análisis y la validación de la consulta GraphQL. En el servidor, las métricas `DIRECTO vuelos.estado` y `ESB vuelos.estado` de `/admin/observabilidad/runtime` miden solo el manejador.',
  ];
  process.stdout.write(`${lineas.join('\n')}\n`);
}

main().catch((error: unknown) => {
  log(error instanceof Error ? error.message : String(error));
  process.exit(1);
});
