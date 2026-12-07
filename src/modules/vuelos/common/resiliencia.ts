/**
 * Resilience primitives for outgoing calls (RDA3 week 15): retry with exponential backoff and full jitter, and a bulkhead
 * (bounded concurrency + bounded queue). Both are generic and have no dependencies.
 *
 * IDEMPOTENCY: `conReintento` re-executes `fn`, so it may only wrap operations that are safe to repeat (for example the
 * absolute stock push `{available_units}` to Booking, which sets a value instead of adding to it). Never wrap a charge, an
 * issuance or any call whose repetition has an effect; those have their own idempotency-key/saga machinery.
 */

export interface OpcionesReintento {
  /** Total attempts, the first one included (>= 1). */
  intentos: number;
  /** Base delay: the ceiling of the wait before attempt n+1 is `min(maxMs, baseMs * 2^(n-1))`. */
  baseMs: number;
  maxMs: number;
  /** Decides whether an error is worth another attempt (default: all of them). */
  esReintentable?: (error: unknown, intento: number) => boolean;
  /** Injectable for tests: a random number in [0, 1) and a sleep. */
  random?: () => number;
  sleep?: (ms: number) => Promise<void>;
  /** Called before each wait, for logs and metrics. */
  alReintentar?: (error: unknown, intento: number, esperaMs: number) => void;
}

const dormir = (ms: number): Promise<void> => new Promise((resolve) => setTimeout(resolve, ms));

/** Ceiling of the wait after the n-th failed attempt (n starts at 1). */
export function techoEspera(intento: number, baseMs: number, maxMs: number): number {
  return Math.min(maxMs, baseMs * 2 ** Math.max(0, intento - 1));
}

/** Runs `fn`; on failure waits a random time in [0, techoEspera) ("full jitter") and tries again, up to `intentos` times. */
export async function conReintento<T>(fn: (intento: number) => Promise<T>, opciones: OpcionesReintento): Promise<T> {
  const intentos = Math.max(1, Math.floor(opciones.intentos));
  const random = opciones.random ?? Math.random;
  const sleep = opciones.sleep ?? dormir;
  for (let intento = 1; ; intento++) {
    try {
      return await fn(intento);
    } catch (error) {
      if (intento >= intentos || (opciones.esReintentable && !opciones.esReintentable(error, intento))) throw error;
      const espera = Math.floor(random() * techoEspera(intento, opciones.baseMs, opciones.maxMs));
      opciones.alReintentar?.(error, intento, espera);
      await sleep(espera);
    }
  }
}

/** Thrown when a bulkhead is full (all slots busy and the queue at its limit): an explicit rejection, never a silent wait. */
export class BulkheadLlenoError extends Error {
  readonly code = 'BULKHEAD_FULL';
  constructor(readonly nombre: string) {
    super(`bulkhead "${nombre}" is full`);
    this.name = 'BulkheadLlenoError';
  }
}

export interface EstadisticasBulkhead {
  nombre: string;
  maxConcurrente: number;
  maxCola: number;
  activos: number;
  enCola: number;
  aceptados: number;
  rechazados: number;
}

/** At most `maxConcurrente` executions at once; up to `maxCola` more wait in order; anything beyond is rejected. */
export class Bulkhead {
  private activos = 0;
  private aceptados = 0;
  private rechazados = 0;
  private readonly cola: Array<() => void> = [];

  constructor(
    readonly nombre: string,
    private readonly maxConcurrente: number,
    private readonly maxCola: number,
  ) {}

  async ejecutar<T>(fn: () => Promise<T>): Promise<T> {
    if (this.activos >= this.maxConcurrente) {
      if (this.cola.length >= this.maxCola) {
        this.rechazados += 1;
        throw new BulkheadLlenoError(this.nombre);
      }
      // The slot is handed over directly by `liberar`, so `activos` never drops in between.
      await new Promise<void>((resolve) => this.cola.push(resolve));
    } else {
      this.activos += 1;
    }
    this.aceptados += 1;
    try {
      return await fn();
    } finally {
      this.liberar();
    }
  }

  private liberar(): void {
    const siguiente = this.cola.shift();
    if (siguiente) siguiente();
    else this.activos -= 1;
  }

  estadisticas(): EstadisticasBulkhead {
    return { nombre: this.nombre, maxConcurrente: this.maxConcurrente, maxCola: this.maxCola, activos: this.activos, enCola: this.cola.length, aceptados: this.aceptados, rechazados: this.rechazados };
  }
}

/** Named bulkheads (one per destination); creating the same name twice returns the same one. Bounded so odd hosts cannot grow it forever. */
export class RegistroBulkheads {
  private readonly porNombre = new Map<string, Bulkhead>();

  constructor(private readonly limite = 200) {}

  obtener(nombre: string, maxConcurrente: number, maxCola: number): Bulkhead {
    let bulkhead = this.porNombre.get(nombre);
    if (!bulkhead) {
      if (this.porNombre.size >= this.limite) {
        const primero = this.porNombre.keys().next().value as string;
        this.porNombre.delete(primero);
      }
      bulkhead = new Bulkhead(nombre, maxConcurrente, maxCola);
      this.porNombre.set(nombre, bulkhead);
    }
    return bulkhead;
  }

  todos(): EstadisticasBulkhead[] {
    return [...this.porNombre.values()].map((b) => b.estadisticas());
  }

  reiniciar(): void {
    this.porNombre.clear();
  }
}

/** Process-wide registry used by the stock push and the webhook dispatcher. */
export const bulkheads = new RegistroBulkheads();
