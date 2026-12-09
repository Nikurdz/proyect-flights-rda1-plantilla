# etl — integración de datos del catálogo de vuelos (RDA3, semana 14)

Lógica pura (sin Nest ni base de datos) del pipeline que ejecuta `scripts/etl/pipeline-catalogo.ts` con `npm run etl:catalogo [-- --cdc]`.

## Qué hay aquí

| Archivo | Qué hace |
|---|---|
| `canonico.ts` | Modelo canónico `VueloCanonico` al que se llevan las dos fuentes |
| `csv.ts` | Lectura del CSV legado (`scripts/etl/fixtures/vuelos-legado.csv`) |
| `transformar.ts` | Transformación de la API y del CSV al modelo canónico |
| `calidad.ts` | 7 reglas de calidad; lo que falla va al dead-letter con su motivo |
| `consolidar.ts` | Une y deduplica las dos fuentes |
| `cdc.ts` | CDC sobre el feed del outbox v2 (`/api/v2/vuelos/eventos`) con checkpoint; asocia cada evento por el `subject` del CloudEvent (id del vuelo) |
| `etl.spec.ts` | 28 pruebas unitarias |

## Cómo se conecta

- Lee solo por API y archivo, nunca la base de otro sistema. La salida va a `etl-out/` (en `.gitignore`).
- Detalle y resultados: [INTEGRACION-DE-DATOS.md](../../../../docs/RDA3/INTEGRACION-DE-DATOS.md).

← Volver a [vuelos](../README.md)
