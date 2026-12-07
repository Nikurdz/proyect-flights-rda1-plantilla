import CircuitBreaker = require('opossum');

/**
 * Registry of circuit breakers keyed by destination (`booking-stock`, `webhook:<host>`), built on opossum. It is separate on
 * purpose from the partner-provider breakers (`ecommerce/integracion`): those belong to registered providers, these protect
 * our own outgoing pushes (stock to Booking, webhook deliveries).
 *
 * While a destination keeps failing (the caller decides what counts as a failure with `esFallo`) the circuit opens and calls
 * fail at once with `CircuitoAbiertoError` instead of piling up on a dead service; after `resetMs` one trial call decides
 * whether it closes again.
 */

export type EstadoCircuito = 'CERRADO' | 'ABIERTO' | 'SEMIABIERTO';

/** Thrown, without calling the destination, while its circuit is open. */
export class CircuitoAbiertoError extends Error {
  readonly code = 'CIRCUIT_OPEN';
  constructor(readonly destino: string) {
    super(`circuit "${destino}" is open`);
    this.name = 'CircuitoAbiertoError';
  }
}

export interface OpcionesCircuito {
  /** How long an open circuit stays open before one trial call. */
  resetMs: number;
  /** Failures needed in the rolling window before the percentage is evaluated. */
  volumen: number;
  /** Share (percent) of failures in the window that opens the circuit. */
  umbralPorcentaje: number;
  ventanaMs: number;
}

export const OPCIONES_CIRCUITO_POR_DEFECTO: OpcionesCircuito = { resetMs: 30_000, volumen: 5, umbralPorcentaje: 50, ventanaMs: 60_000 };

export interface OpcionesEjecucion {
  /** True when the error is a failure of the destination (network, timeout, 5xx). Default: every error. Only used when the circuit is created. */
  esFallo?: (error: unknown) => boolean;
  /** Overrides the registry defaults; only used when the circuit is created. */
  opciones?: Partial<OpcionesCircuito>;
}

type Accion = () => Promise<unknown>;

export class RegistroCircuitos {
  private readonly breakers = new Map<string, CircuitBreaker<[Accion], unknown>>();

  constructor(
    private readonly porDefecto: OpcionesCircuito = OPCIONES_CIRCUITO_POR_DEFECTO,
    private readonly limite = 200,
  ) {}

  async ejecutar<T>(destino: string, accion: () => Promise<T>, opciones: OpcionesEjecucion = {}): Promise<T> {
    try {
      return (await this.breaker(destino, opciones).fire(accion)) as T;
    } catch (error) {
      if ((error as { code?: string }).code === 'EOPENBREAKER') throw new CircuitoAbiertoError(destino);
      throw error;
    }
  }

  /** `CERRADO` for a destination never used. */
  estado(destino: string): EstadoCircuito {
    const breaker = this.breakers.get(destino);
    if (!breaker || breaker.closed) return 'CERRADO';
    return breaker.opened ? 'ABIERTO' : 'SEMIABIERTO';
  }

  todos(): Array<{ destino: string; estado: EstadoCircuito }> {
    return [...this.breakers.keys()].map((destino) => ({ destino, estado: this.estado(destino) }));
  }

  /** The most degraded state of the circuits (ABIERTO > SEMIABIERTO > CERRADO); `incluir` narrows which destinations count (all by default). */
  peorEstado(incluir: (destino: string) => boolean = () => true): EstadoCircuito {
    const estados = this.todos().filter((c) => incluir(c.destino)).map((c) => c.estado);
    if (estados.includes('ABIERTO')) return 'ABIERTO';
    if (estados.includes('SEMIABIERTO')) return 'SEMIABIERTO';
    return 'CERRADO';
  }

  /** Closes a circuit by hand (someone who knows the destination is back). */
  reiniciar(destino: string): void {
    this.breakers.get(destino)?.close();
  }

  /** Stops every breaker and forgets them (tests, shutdown). */
  limpiar(): void {
    for (const breaker of this.breakers.values()) breaker.shutdown();
    this.breakers.clear();
  }

  private breaker(destino: string, opciones: OpcionesEjecucion): CircuitBreaker<[Accion], unknown> {
    let breaker = this.breakers.get(destino);
    if (!breaker) {
      if (this.breakers.size >= this.limite) {
        // A flood of distinct hosts must not grow memory without limit: forget the oldest circuit.
        const primero = this.breakers.keys().next().value as string;
        this.breakers.get(primero)?.shutdown();
        this.breakers.delete(primero);
      }
      const o = { ...this.porDefecto, ...opciones.opciones };
      const esFallo = opciones.esFallo ?? (() => true);
      breaker = new CircuitBreaker<[Accion], unknown>((accion) => accion(), {
        timeout: false, // the HTTP client already bounds the wait
        errorFilter: (error: unknown) => !esFallo(error), // opossum: true = "not a failure"
        errorThresholdPercentage: o.umbralPorcentaje,
        volumeThreshold: o.volumen,
        resetTimeout: o.resetMs,
        rollingCountTimeout: o.ventanaMs,
      });
      this.breakers.set(destino, breaker);
    }
    return breaker;
  }
}

/** Process-wide registry used by the stock push, the webhook dispatcher, the v2 health and the admin chaos view. */
export const circuitos = new RegistroCircuitos();
