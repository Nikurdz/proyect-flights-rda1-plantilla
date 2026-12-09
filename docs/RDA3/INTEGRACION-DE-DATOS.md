# Integración de datos (Semana 14) — pipeline ETL del catálogo de vuelos

Fecha: 2026-12-07 · Plan: `docs/planes/2026-12-07-rda3-semanas-12-16.md` (sección C).

## Qué hace

`npm run etl:catalogo` consolida el catálogo de vuelos desde dos fuentes heterogéneas en un modelo
canónico, con reglas de calidad y dead-letter. La lógica es pura y probada (`src/modules/vuelos/etl/`,
26 tests); el runner es `scripts/etl/pipeline-catalogo.ts`.

| Fase | Detalle |
|---|---|
| Extraer A | API pública `GET /api/v1/disponibilidad` por ruta (`ETL_ROUTES`) y día (`ETL_DAYS`, por defecto 3). **Nunca** la base de datos de otro servicio. Si una llamada falla, avisa y sigue. |
| Extraer B | Archivo legado `scripts/etl/fixtures/vuelos-legado.csv`: `;`, IATA en minúsculas, hora local de Ecuador, precios con coma decimal; fechas `{{D+n}}` relativas a hoy para que no caduque. |
| Transformar | `VueloCanonico {codigoVuelo, origen, destino, salidaUtc, llegadaUtc, precioMinor, moneda:'USD', fuente}`; dinero en minor units (`toMinorUnits`), Ecuador → UTC. |
| Calidad | `COMPLETITUD`, `FORMATO`, `PRECIO_POSITIVO`, `MONEDA_USD`, `IATA_VALIDO` (catálogo sembrado, origen ≠ destino), `SALIDA_ANTES_LLEGADA`, `UNICIDAD` (código + salida; la API gana al legado). |
| Dead-letter | `etl-out/dead-letter.jsonl`: cada registro inválido con **todos** sus motivos, línea y registro crudo. Nunca detiene el lote; todo lo leído termina en el catálogo o en la dead-letter (hay test). |
| Cargar | `etl-out/catalogo-consolidado.json` + `etl-out/resumen.json` (conteos por fuente y regla, duración, llamadas fallidas). `etl-out/` está en `.gitignore`. |

## CDC incremental (`npm run etl:catalogo -- --cdc`)

Lee el feed del outbox `GET /api/v2/vuelos/eventos?after=<cursor>` (token OAuth2 `client_credentials` con
`PARTNER_CLIENT_ID/SECRET`, `X-User-Id` = `ETL_USER_ID`), guarda `metadata.next_after` en
`etl-out/checkpoint.json` junto con el catálogo en cada página, y aplica:
`flight.cancelled` → `CANCELADO`; `flight.schedule_changed` → mueve la salida conservando la duración;
`flight.status_changed` → retraso y estado. `booking.*`/`hold.*` no cambian el catálogo y quedan como
`IGNORADO` en la bitácora.

Es CDC **basado en un feed de eventos** (cursor sobre `vuelos_outbox.seq`), no log-based (Debezium sobre el
WAL): latencia de segundos sin acoplarse al esquema interno, y sin acceso a la base del servicio.

## Resultado verificado

Corrida del 2026-12-07 contra la API local (base desechable sembrada):

| Fuente | Leídos | Válidos | Rechazados | De ellos duplicados |
|---|---|---|---|---|
| API (`/disponibilidad`, 27 llamadas, 0 fallidas) | 96 | 96 | 0 | 0 |
| Legado (CSV) | 20 | 7 | 13 | 2 |

Consolidados: **103**, dead-letter: **13**, en 430 ms. Reglas disparadas: `COMPLETITUD` 3, `FORMATO` 2,
`PRECIO_POSITIVO` 2, `IATA_VALIDO` 2, `UNICIDAD` 2 (una fila repetida en el propio CSV y una que coincide
con un vuelo de la API, que gana), `MONEDA_USD` 1, `SALIDA_ANTES_LLEGADA` 1.

### Problema de interoperabilidad encontrado y resuelto (CDC)

La primera corrida del CDC marcó como cancelado el **LA2402 del 8 de diciembre** cuando el evento
`flight.cancelled` era del **LA2402 del 10**: el `data` del evento no trae fecha y el pipeline buscaba por
código de vuelo. El CloudEvent sí identifica el vuelo en `subject` (= id del vuelo), que es el mismo
`itinerarioId` de `/disponibilidad`. Corrección: el modelo canónico conserva `vueloId` y el CDC asocia
**por id** (heurística por código solo si no hay `subject`); la bitácora dice qué método se usó.
Verificado: cancelado el AV123 del 10, el CDC registró `AV123 2026-12-10T10:00Z -> CANCELADO (por id)` y
los AV123 del 8 y 9 siguieron `ACTIVO`. Tests: `etl.spec.ts` (28).

## ETL vs ELT, y por qué no Airflow / Kafka Connect aquí

- **ETL** porque la transformación (zonas horarias, dinero, reglas) es lógica de dominio que queremos
  probar con tests antes de cargar; el destino es un archivo, no un warehouse con cómputo propio (donde
  ELT tendría sentido).
- **Airflow/Dagster** orquestan muchos pasos con dependencias, reintentos y calendario; con un pipeline de
  un paso basta `npm run` (o un cron). **Kafka Connect/Debezium** son para streaming continuo log-based;
  el outbox con cursor ya da el flujo incremental que necesitamos.

## Si el pipeline creciera a 10 fuentes

Cada fuente nueva sería un adaptador `mapearX` al mismo `VueloCanonico` (no N×N traductores), las reglas
de calidad se quedan iguales, y entonces sí convendría un orquestador (Airflow/Dagster) para paralelizar
extracciones, reintentar por fuente y alertar sobre el tamaño de la dead-letter.
