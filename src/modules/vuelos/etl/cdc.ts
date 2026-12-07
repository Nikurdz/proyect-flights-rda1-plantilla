import { EstadoVuelo, VueloCanonico } from './canonico';

/** Lo que el ETL necesita de un CloudEvent del feed `GET /api/v2/vuelos/eventos`. */
export interface EventoFeed {
  id: string;
  type: string;
  time?: string;
  subject?: string;
  data?: Record<string, unknown>;
}

export interface ResultadoCdc {
  vuelos: VueloCanonico[];
  /** Una línea por evento: qué se aplicó, o por qué no. */
  bitacora: string[];
  aplicados: number;
  ignorados: number;
}

const PREFIJO = 'ec.edu.epn.booking.vuelos.';
const DIA = 86_400_000;
const nombreCorto = (type: string): string => (type.startsWith(PREFIJO) ? type.slice(PREFIJO.length) : type);

const instante = (v: unknown): number | null => {
  if (typeof v !== 'string') return null;
  const t = new Date(v).getTime();
  return Number.isNaN(t) ? null : t;
};

/**
 * El vuelo de la tienda al que se refiere un evento: mismo código y, si el evento trae un instante de referencia, el más
 * cercano (a menos de 24 h). Sin referencia, el primero que sale a partir del momento del evento.
 */
function buscarVuelo(vuelos: VueloCanonico[], codigo: string, referencia: number | null, desde: number | null, subject?: string): { v?: VueloCanonico; metodo: string } {
  const porId = subject ? vuelos.find((v) => v.vueloId === subject) : undefined;
  if (porId) return { v: porId, metodo: 'por id' };
  return { v: buscarPorCodigo(vuelos, codigo, referencia, desde), metodo: 'heurística' };
}

function buscarPorCodigo(vuelos: VueloCanonico[], codigo: string, referencia: number | null, desde: number | null): VueloCanonico | undefined {
  const mismos = vuelos.filter((v) => v.codigoVuelo === codigo);
  if (referencia !== null) {
    const cerca = mismos.map((v) => ({ v, d: Math.abs(new Date(v.salidaUtc).getTime() - referencia) })).filter((x) => x.d < DIA).sort((a, b) => a.d - b.d);
    return cerca[0]?.v;
  }
  const futuros = mismos.filter((v) => desde === null || new Date(v.salidaUtc).getTime() >= desde).sort((a, b) => a.salidaUtc.localeCompare(b.salidaUtc));
  return futuros[0];
}

/** Aplica los eventos de vuelo a la tienda consolidada, en orden. Función pura: devuelve copias; los eventos de reserva no cambian el catálogo. */
export function aplicarEventos(tienda: VueloCanonico[], eventos: EventoFeed[]): ResultadoCdc {
  const vuelos = tienda.map((v) => ({ ...v }));
  const bitacora: string[] = [];
  let aplicados = 0;
  let ignorados = 0;
  const ignorar = (e: EventoFeed, motivo: string) => {
    ignorados++;
    bitacora.push(`IGNORADO ${nombreCorto(e.type)} ${e.id}: ${motivo}`);
  };
  const ok = (e: EventoFeed, v: VueloCanonico, cambio: string, metodo: string) => {
    v.ultimoEvento = e.id;
    aplicados++;
    bitacora.push(`APLICADO ${nombreCorto(e.type)} ${e.id}: ${v.codigoVuelo} ${v.salidaUtc} ${cambio} (${metodo})`);
  };

  for (const e of eventos) {
    const tipo = nombreCorto(e.type);
    const data = e.data ?? {};
    const momento = instante(e.time);
    const codigo = typeof data.flightNumber === 'string' ? data.flightNumber.toUpperCase() : '';
    if (!tipo.startsWith('flight.')) {
      ignorar(e, 'no cambia horarios ni estado de ningún vuelo del catálogo');
      continue;
    }
    if (!codigo) {
      ignorar(e, 'el evento no trae flightNumber');
      continue;
    }
    if (tipo === 'flight.cancelled') {
      const { v, metodo } = buscarVuelo(vuelos, codigo, instante(data.date), momento, e.subject);
      if (!v) ignorar(e, `vuelo ${codigo} no está en el catálogo`);
      else {
        v.estado = 'CANCELADO';
        ok(e, v, '-> CANCELADO', metodo);
      }
    } else if (tipo === 'flight.schedule_changed') {
      const nueva = instante(data.newDepartureAt);
      if (nueva === null) {
        ignorar(e, 'newDepartureAt ausente o inválido');
        continue;
      }
      const { v, metodo } = buscarVuelo(vuelos, codigo, nueva, null, e.subject);
      if (!v) ignorar(e, `vuelo ${codigo} no está en el catálogo cerca de ${data.newDepartureAt as string}`);
      else {
        const duracion = new Date(v.llegadaUtc).getTime() - new Date(v.salidaUtc).getTime();
        v.salidaUtc = new Date(nueva).toISOString();
        v.llegadaUtc = new Date(nueva + duracion).toISOString();
        ok(e, v, `reprogramado, nueva salida ${v.salidaUtc}`, metodo);
      }
    } else if (tipo === 'flight.status_changed') {
      const dia = typeof data.date === 'string' ? instante(`${data.date}T12:00:00Z`) : null;
      const { v, metodo } = buscarVuelo(vuelos, codigo, dia, momento, e.subject);
      if (!v) {
        ignorar(e, `vuelo ${codigo} no está en el catálogo`);
        continue;
      }
      const salida = instante(data.estimatedDepartureAt);
      const llegada = instante(data.estimatedArrivalAt);
      if (salida !== null) v.salidaUtc = new Date(salida).toISOString();
      if (llegada !== null) v.llegadaUtc = new Date(llegada).toISOString();
      const nuevo = typeof data.newStatus === 'string' ? data.newStatus.toUpperCase() : '';
      const estado: EstadoVuelo | undefined = nuevo === 'CANCELLED' ? 'CANCELADO' : nuevo === 'DELAYED' ? 'RETRASADO' : nuevo ? 'ACTIVO' : undefined;
      if (estado) v.estado = estado;
      ok(e, v, `estado ${nuevo || '(sin cambio)'}${typeof data.delayMinutes === 'number' ? `, retraso ${data.delayMinutes} min` : ''}`, metodo);
    } else ignorar(e, 'evento de vuelo sin regla en el ETL');
  }
  return { vuelos, bitacora, aplicados, ignorados };
}
