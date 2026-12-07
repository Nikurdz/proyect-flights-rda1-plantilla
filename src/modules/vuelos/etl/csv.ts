import { FilaLegado } from './canonico';

/** Parte un texto CSV en filas (comillas dobles y `""` escapado; saltos de línea dentro de comillas). Ignora líneas en blanco. */
export function parseCsv(text: string, separador = ';'): { linea: number; celdas: string[] }[] {
  const filas: { linea: number; celdas: string[] }[] = [];
  const source = text.replace(/^\uFEFF/, '');
  let celdas: string[] = [];
  let actual = '';
  let enComillas = false;
  let linea = 1;
  let lineaInicio = 1;
  const cerrarFila = () => {
    celdas.push(actual);
    if (celdas.some((c) => c.trim() !== '')) filas.push({ linea: lineaInicio, celdas });
    celdas = [];
    actual = '';
  };
  for (let i = 0; i < source.length; i++) {
    const ch = source[i];
    if (enComillas) {
      if (ch === '"' && source[i + 1] === '"') {
        actual += '"';
        i++;
      } else if (ch === '"') enComillas = false;
      else {
        if (ch === '\n') linea++;
        actual += ch;
      }
    } else if (ch === '"') enComillas = true;
    else if (ch === separador) {
      celdas.push(actual);
      actual = '';
    } else if (ch === '\n' || ch === '\r') {
      if (ch === '\r' && source[i + 1] === '\n') i++;
      cerrarFila();
      linea++;
      lineaInicio = linea;
    } else actual += ch;
  }
  if (actual !== '' || celdas.length > 0) cerrarFila();
  return filas;
}

/** CSV con cabecera → objetos. Una fila con menos celdas deja vacías las que faltan (la regla de completitud la rechaza luego). */
export function leerLegado(text: string, separador = ';'): { linea: number; fila: FilaLegado }[] {
  const [cabecera, ...resto] = parseCsv(text, separador);
  if (!cabecera) return [];
  const nombres = cabecera.celdas.map((c) => c.trim().toLowerCase());
  return resto.map(({ linea, celdas }) => ({
    linea,
    fila: Object.fromEntries(nombres.map((n, i) => [n, (celdas[i] ?? '').trim()])),
  }));
}

/** Sustituye `{{D+n}}` por la fecha (AAAA-MM-DD) de `hoy` más n días, para que el CSV de ejemplo no caduque. */
export function expandirFechasRelativas(text: string, hoy: string): string {
  return text.replace(/\{\{D\+(\d{1,3})\}\}/g, (_m, dias: string) => new Date(new Date(`${hoy}T00:00:00.000Z`).getTime() + Number(dias) * 86_400_000).toISOString().slice(0, 10));
}
