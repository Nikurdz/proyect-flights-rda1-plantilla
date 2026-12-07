import type { ChaosConfig } from './vuelos-config';

/**
 * Chaos injection for resilience drills (game day). Off unless `CHAOS_ENABLED=true` (and the config refuses that in
 * production). A call site names its destination (`booking-stock`, `webhooks`, `estado-vuelo`...); when chaos is on and the
 * destination is listed in `CHAOS_TARGETS` (or the list has `*`), the call first waits `CHAOS_LATENCY_MS` and then fails with
 * `CaosInyectadoError` with probability `CHAOS_FAIL_RATE`.
 */

export class CaosInyectadoError extends Error {
  readonly code = 'CAOS_INYECTADO';
  constructor(readonly destino: string) {
    super(`chaos injected on "${destino}"`);
    this.name = 'CaosInyectadoError';
  }
}

interface Dependencias {
  random: () => number;
  sleep: (ms: number) => Promise<void>;
}

const APAGADO: ChaosConfig = { enabled: false, failRate: 0, latencyMs: 0, targets: [] };
const REAL: Dependencias = { random: Math.random, sleep: (ms) => new Promise((resolve) => setTimeout(resolve, ms)) };

let actual: ChaosConfig = APAGADO;
let deps: Dependencias = REAL;

/** Installs the validated configuration (called once at boot by the core module). `dependencias` is for tests. */
export function configurarCaos(config: ChaosConfig | undefined, dependencias?: Partial<Dependencias>): void {
  actual = config ?? APAGADO;
  deps = { ...REAL, ...dependencias };
}

export function configuracionCaos(): Readonly<ChaosConfig> {
  return actual;
}

export function caosActivoPara(destino: string): boolean {
  return actual.enabled && (actual.targets.includes('*') || actual.targets.includes(destino));
}

/** No-op unless chaos is enabled for `destino`; otherwise adds the latency and fails at random. */
export async function inyectarCaos(destino: string): Promise<void> {
  if (!caosActivoPara(destino)) return;
  if (actual.latencyMs > 0) await deps.sleep(actual.latencyMs);
  if (deps.random() < actual.failRate) throw new CaosInyectadoError(destino);
}

/** True with probability `CHAOS_FAIL_RATE` while chaos is enabled (the `flaky` drill route). */
export function fallaAlAzar(): boolean {
  return actual.enabled && deps.random() < actual.failRate;
}
