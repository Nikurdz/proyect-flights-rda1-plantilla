/** Modelo canónico del ETL del catálogo de vuelos (semana 14) y los tipos de los registros crudos de cada fuente. */

export type FuenteVuelo = 'API' | 'LEGADO';

export type EstadoVuelo = 'ACTIVO' | 'CANCELADO' | 'RETRASADO';

export interface VueloCanonico {
  codigoVuelo: string;
  origen: string;
  destino: string;
  /** Instante UTC ISO (`...Z`). */
  salidaUtc: string;
  llegadaUtc: string;
  /** Unidades menores (centavos). */
  precioMinor: number;
  moneda: 'USD';
  fuente: FuenteVuelo;
  /** Solo lo escribe el CDC. */
  estado?: EstadoVuelo;
  /** Id del último evento CDC aplicado a este vuelo. */
  ultimoEvento?: string;
  /** Id del vuelo en la API (`itinerarioId`; coincide con el `subject` de los eventos). Los registros legados no lo tienen. */
  vueloId?: string;
}

/** Un registro de una fuente ya llevado a la forma canónica pero todavía sin validar (los campos pueden faltar o estar mal). */
export interface Candidato {
  fuente: FuenteVuelo;
  /** Línea del CSV (1 = cabecera) o posición en la respuesta de la API. */
  referencia: number;
  codigoVuelo: string;
  origen: string;
  destino: string;
  salidaUtc: string | null;
  llegadaUtc: string | null;
  precioMinor: number | null;
  moneda: string;
  /** Id del vuelo en la API; solo la fuente API lo trae. */
  vueloId?: string;
  /** Campos que venían vacíos o con un formato que no se pudo interpretar, ya nombrados. */
  faltantes: string[];
  malFormados: string[];
  crudo: unknown;
}

export type Regla = 'COMPLETITUD' | 'FORMATO' | 'PRECIO_POSITIVO' | 'MONEDA_USD' | 'IATA_VALIDO' | 'SALIDA_ANTES_LLEGADA' | 'UNICIDAD';

export interface Motivo {
  regla: Regla;
  detalle: string;
}

export interface DeadLetter {
  fuente: FuenteVuelo;
  referencia: number;
  codigoVuelo: string;
  motivos: Motivo[];
  crudo: unknown;
  rechazadoEn: string;
}

/** Una fila del CSV legado tal como viene: solo texto. */
export type FilaLegado = Record<string, string>;

/** El subconjunto de `GET /disponibilidad` que el ETL lee. */
export interface ItinerarioApi {
  itinerarioId?: string;
  numeroVuelo?: string;
  origen?: { iata?: string };
  destino?: { iata?: string };
  salida?: string;
  llegada?: string;
  precioDesde?: { moneda?: string; monto?: string };
}
