import { Candidato, DeadLetter, FuenteVuelo, Motivo, Regla, VueloCanonico } from './canonico';
import { aCanonico, claveVuelo, IATA_CONOCIDOS, validar } from './calidad';

export interface ResumenFuente {
  leidos: number;
  validos: number;
  rechazados: number;
  /** Válidos que se descartaron por duplicados (cuentan también en `rechazados`). */
  duplicados: number;
}

export interface ResultadoConsolidado {
  vuelos: VueloCanonico[];
  deadLetter: DeadLetter[];
  porFuente: Record<FuenteVuelo, ResumenFuente>;
  porRegla: Partial<Record<Regla, number>>;
}

const vacio = (): ResumenFuente => ({ leidos: 0, validos: 0, rechazados: 0, duplicados: 0 });

/**
 * Valida y consolida los candidatos de todas las fuentes. Un registro inválido va al dead-letter con todos sus motivos y
 * el proceso sigue. Unicidad por codigoVuelo + salidaUtc: la API gana sobre el legado; dentro de la misma fuente gana el primero.
 */
export function consolidar(candidatos: Candidato[], opciones: { ahora?: Date; iataValidos?: ReadonlySet<string> } = {}): ResultadoConsolidado {
  const ahora = (opciones.ahora ?? new Date()).toISOString();
  const iata = opciones.iataValidos ?? IATA_CONOCIDOS;
  const porFuente: Record<FuenteVuelo, ResumenFuente> = { API: vacio(), LEGADO: vacio() };
  const porRegla: Partial<Record<Regla, number>> = {};
  const deadLetter: DeadLetter[] = [];

  const rechazar = (c: Candidato, motivos: Motivo[], duplicado = false) => {
    deadLetter.push({ fuente: c.fuente, referencia: c.referencia, codigoVuelo: c.codigoVuelo, motivos, crudo: c.crudo, rechazadoEn: ahora });
    porFuente[c.fuente].rechazados++;
    if (duplicado) porFuente[c.fuente].duplicados++;
    for (const regla of new Set(motivos.map((m) => m.regla))) porRegla[regla] = (porRegla[regla] ?? 0) + 1;
  };

  const validos: { c: Candidato; v: VueloCanonico }[] = [];
  for (const c of candidatos) {
    porFuente[c.fuente].leidos++;
    const motivos = validar(c, iata);
    if (motivos.length) rechazar(c, motivos);
    else validos.push({ c, v: aCanonico(c) });
  }

  // La API primero (el sort es estable): el que llega antes a la tabla de claves es el que se queda.
  validos.sort((a, b) => (a.v.fuente === b.v.fuente ? 0 : a.v.fuente === 'API' ? -1 : 1));
  const vistos = new Map<string, VueloCanonico>();
  const finales: VueloCanonico[] = [];
  for (const { c, v } of validos) {
    const clave = claveVuelo(v);
    const ganador = vistos.get(clave);
    if (ganador) {
      rechazar(c, [{ regla: 'UNICIDAD', detalle: `duplicado de ${clave} ya consolidado desde ${ganador.fuente}` }], true);
      continue;
    }
    vistos.set(clave, v);
    finales.push(v);
    porFuente[v.fuente].validos++;
  }
  finales.sort((a, b) => a.salidaUtc.localeCompare(b.salidaUtc) || a.codigoVuelo.localeCompare(b.codigoVuelo));
  return { vuelos: finales, deadLetter, porFuente, porRegla };
}
