import type { Request } from 'express';
import { Actor, actorOf } from './correlation';
import { registrarAccion } from './traza-acciones';

// A scan or a flood of bad tokens must not turn into a flood of database rows: past this many per window the rest is dropped.
const MAX_POR_VENTANA = 120;
const VENTANA_MS = 60_000;
let ventanaDesde = 0;
let enVentana = 0;

/** For tests. */
export function reiniciarLimiteAccesosDenegados(): void {
  ventanaDesde = 0;
  enVentana = 0;
}

/** Method and path without the query string (it may carry tokens), cleaned of control characters and bounded. */
function rutaSegura(request: Pick<Request, 'method' | 'path' | 'originalUrl'>): string {
  const path = (request.path ?? request.originalUrl ?? '').split('?')[0];
  return `${request.method} ${path}`.replace(/[^\x20-\x7e]/g, '').slice(0, 120);
}

/**
 * Records a refused request (401/403) in the audit trail as `acceso.denegado`: status, method + path, the actor when the
 * token was valid, and a short reason. Never the token, e-mail or secrets. Cheap, bounded and best effort: it never throws.
 */
export function registrarAccesoDenegado(request: Pick<Request, 'method' | 'path' | 'originalUrl'>, status: number, motivo: string, claims?: { ownerId: string; kind?: string; roles?: string[] } | null): void {
  try {
    const ahora = Date.now();
    if (ahora - ventanaDesde > VENTANA_MS) {
      ventanaDesde = ahora;
      enVentana = 0;
    }
    if (enVentana >= MAX_POR_VENTANA) return;
    enVentana += 1;
    const actor: Actor | undefined = actorOf(claims);
    const ruta = rutaSegura(request);
    registrarAccion({
      tipo: 'acceso.denegado',
      agregadoId: actor?.id ?? 'anonimo',
      resumen: `http=${status} ${ruta} motivo=${motivo}`,
      estado: 'ERROR',
      ...(actor ? { actor } : {}),
    });
  } catch {
    // The trail is best effort.
  }
}
