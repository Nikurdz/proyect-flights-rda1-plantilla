# docs/RDA3 — documentos de la etapa RDA3 (semanas 12-16)

Etapa vigente. Alcance acordado: **solo el módulo Vuelos**; la integración con socios (Atracciones, Autos,
Alojamientos) no se tocó. Plan: [2026-12-07-rda3-semanas-12-16](../planes/2026-12-07-rda3-semanas-12-16.md).

## Qué hay aquí

| Documento | Semana | Contenido |
|---|---|---|
| [CUMPLIMIENTO-SEMANAS-12-16.md](CUMPLIMIENTO-SEMANAS-12-16.md) | 12-16 | Cada requisito de los libros con su estado y evidencia, problemas de interoperabilidad resueltos, uso crítico de IA |
| [INTEROPERABILIDAD.md](INTEROPERABILIDAD.md) | 12 | JSON-LD (schema.org `Flight`/`Offer`/`FlightReservation`) y HAL por `Accept`, sin cambiar el JSON por defecto |
| [ESB-VS-DIRECTO.md](ESB-VS-DIRECTO.md) | 13 | El mismo caso (estado de vuelo) por GraphQL/ESB y por REST directo: latencia medida y qué pasa al apagar cada pieza |
| [INTEGRACION-DE-DATOS.md](INTEGRACION-DE-DATOS.md) | 14 | Pipeline ETL (API + CSV legado), 7 reglas de calidad, dead-letter y CDC sobre el feed del outbox |
| [GAME-DAY.md](GAME-DAY.md) | 15 | Caos inyectado, circuito abierto y recuperado, respuestas degradadas, RabbitMQ caído; hipótesis no probadas declaradas |
| [PRUEBAS-TRANSACCIONALES.md](PRUEBAS-TRANSACCIONALES.md) | 15-16 | Concurrencia en vivo (idempotencia, asiento, último cupo, pago rechazado) e invariantes en la base: todas en 0 |
| [GUIA-DEFENSA-RETO3.md](GUIA-DEFENSA-RETO3.md) | 16 | Guion de la defensa: arquitectura, demo con traza en Jaeger, fallo controlado, preguntas probables |
| [MIGRACION-FLUTTER.md](MIGRACION-FLUTTER.md) | — | App Flutter (web, Android, Windows): paridad 31/31, rendimiento, accesibilidad y runbook del cambio (no ejecutado) |
| [auditorias/](auditorias/README.md) | — | Auditoría C15 del sistema completo (versión completa y corta) |

`Doc_RDA3_Implementar/` (libros de la clase convertidos a Markdown) es material local y no se versiona.

## Dónde está en el código

| Tema | Código |
|---|---|
| Negociación de contenido | `src/modules/vuelos/ecommerce/interop/representaciones.ts` |
| ESB vs directo | `src/modules/vuelos/gateway/` (query `estadoVuelo`), `scripts/comparar-esb-directo.ts` (`npm run comparar:esb`) |
| ETL y CDC | `src/modules/vuelos/etl/`, `scripts/etl/` (`npm run etl:catalogo [-- --cdc]`, salida en `etl-out/`) |
| Retry, bulkhead, circuit breaker, caos | `src/modules/vuelos/common/resiliencia.ts`, `circuitos.ts`, `caos.ts`; `/admin/caos/*` |
| Modo degradado | `src/modules/vuelos/ecommerce/bff/bff-ordenes.service.ts` (`degradado: true`) |
| Trazas OpenTelemetry | `src/tracing.ts`, `src/modules/vuelos/common/tracing.ts`; Jaeger con `docker compose --profile observabilidad up -d` |
| Auditoría de rutas | `src/modules/vuelos/testing/superficie-rutas.integration.spec.ts` |
| Clientes resilientes | Flutter `app_flutter/lib/core/api/request_resilience.dart`; React `frontend/src/api/resilience.ts` |

## Cómo se conecta

- Nada de RDA3 cambió endpoints, contratos de payload ni la conexión con Booking: el `/health` v2 refleja el
  estado real del circuito del stock y el push reintenta con backoff.
- Las etapas anteriores: [RDA2](../RDA2/README.md) (semanas 6-11) y [RDA1](../RDA1/README.md).

← Volver a [docs/README.md](../README.md)
