# Cumplimiento RDA3 — Semanas 12 a 16 (solo Vuelos)

Fecha: 2026-12-07 · Fuente de los requisitos: `Doc_RDA3_Implementar/Semana NN - Libro de la clase.md`
(checklists de cada práctica) · Plan: `docs/planes/2026-12-07-rda3-semanas-12-16.md`.
Alcance acordado: solo el módulo Vuelos; la integración con socios (Atracciones/Autos/Alojamientos) no se tocó.

| Semana | Requisito del libro | Estado | Evidencia |
|---|---|---|---|
| 12 | JSON-LD (`@context`, `@type`, `priceCurrency`) | Hecho | `ecommerce/interop/representaciones.ts`; `Accept: application/ld+json` en `/disponibilidad`, `/itinerarios/{id}/tarifas`, `/web/ordenes/{n}` — `INTEROPERABILIDAD.md` |
| 12 | HAL (`_links`, `_embedded`, `application/hal+json`) | Hecho | mismas rutas con `Accept: application/hal+json` |
| 12 | Recurso de un estándar sectorial | Hecho | schema.org `FlightReservation` para la orden (sin datos personales) |
| 12 | Función de transformación documentada + test de formato | Hecho | `representaciones.spec.ts` (16, JSON Schema con ajv) |
| 13 | Flujo orquestado y directo del mismo caso | Hecho | `vuelos.estado` (GraphQL/ESB) vs `GET /flights/{n}/status` — `ESB-VS-DIRECTO.md` |
| 13 | Latencia medida de ambos | Hecho | `npm run comparar:esb`: p50 3.7 / 3.7 ms |
| 13 | Qué pasa al apagar el orquestador vs un servicio | Hecho | tabla en `ESB-VS-DIRECTO.md` |
| 13 | Aggregator (≥ 2 fuentes) | Hecho | `GET /web/ordenes/{n}` (orden + estado de vuelo + factura) |
| 14 | Pipeline 2 fuentes por API/archivo, nunca BD ajena | Hecho | `npm run etl:catalogo` — `INTEGRACION-DE-DATOS.md` |
| 14 | ≥ 2 reglas de calidad reales + dead-letter | Hecho | 7 reglas; 13 registros en `dead-letter.jsonl` con motivo |
| 14 | CDC | Hecho | `--cdc` sobre el feed del outbox con checkpoint; bug de asociación encontrado y corregido |
| 15 | Idempotency-Key | Hecho (previo) | `services/idempotency.service.ts`; los clientes reutilizan la clave al reintentar |
| 15 | Retry con backoff | Hecho | `common/resiliencia.ts`; 93 % entregado con 40 % de fallos inyectados |
| 15 | Circuit breaker por destino, observado abrir y half-open | Hecho | `common/circuitos.ts`; `GAME-DAY.md` 12:45:31 ABIERTO → CERRADO |
| 15 | Bulkhead | Hecho | `Bulkhead` por destino (stock, webhooks por host) |
| 15 | Fallback explícito (`degradado: true`) | Hecho | `/web/ordenes/{n}`: 7/20 degradadas con 200 bajo 40 % de caos |
| 15 | DLQ con alerta | Hecho | RabbitMQ `dlq.alerta`; webhooks `webhook.dead.alerta` + gauge |
| 15 | Chaos Engineering / game day | Hecho | `CHAOS_*` (rechazado en producción), `/admin/caos/*`, `GAME-DAY.md` |
| 16 | Arquitectura híbrida: REST, gRPC, GraphQL, eventos, gateway | Hecho (previo) | `docs/02-arquitectura/ARQUITECTURA-CAPAS.md`, `deploy/gateway/kong.yml` |
| 16 | Traza única desde el móvil hasta el último paso | Hecho | OpenTelemetry (`src/tracing.ts`), Jaeger (`--profile observabilidad`), `traceparent` en HTTP y AMQP; compra desde Flutter = 1 traza, 237 spans |
| 16 | Cliente móvil: misma `Idempotency-Key` en reintentos; 401 ≠ compra fallida; transitorio vs permanente | Hecho | `app_flutter/lib/core/api/request_resilience.dart`, `payment_form.dart` (paridad en React) |
| 16 | Auditoría de superficie (ninguna escritura sin guard, ninguna ruta `debug`) | Hecho | `testing/superficie-rutas.integration.spec.ts`: 144 rutas, 62 de escritura, 0 desprotegidas |
| 16 | Pruebas sobre el sistema integrado (Jest + Pact) | Hecho | `npm test` con integración, Pact provider y consumer, Flutter unit/widget/e2e en Windows |

## Problemas de interoperabilidad detectados y resueltos (criterio 2, 60 %)

1. **CDC asociaba eventos al vuelo equivocado**: el pipeline buscaba por código de vuelo; el CloudEvent
   identifica el vuelo en `subject`. Corregido para asociar por id (`INTEGRACION-DE-DATOS.md`).
2. **CORS bloqueaba `traceparent`**: la API permitía `X-Correlation-Id` pero no `traceparent`, así que una
   app web que lo enviara rompería el preflight de **todas** las llamadas. Se añadió a `allowedHeaders`;
   las builds web lo envían solo con `SEND_TRACEPARENT`/`VITE_SEND_TRACEPARENT` hasta desplegar la API.
3. **`/health` v2 hubiera reportado OPEN por un webhook ajeno**: el estado del circuito para Booking ahora
   considera solo las dependencias del nodo, no los suscriptores de webhooks.
4. **Contrato v2 decía "siempre CLOSED"**: se actualizó el overlay y se regeneró el contrato.
5. **401 durante la compra se mostraba como "pago fallido"** aunque la orden pudo emitirse: ahora el
   cliente ofrece recuperar la orden.

## Uso crítico de agentes de IA (criterio 3, 20 %)

| Tarea | Agente | Decisión propia / verificación humana |
|---|---|---|
| Convertir los libros PDF a Markdown | Claude Code + MarkItDown | Se verificó que ningún PDF fuera escaneado |
| Comparar requisitos vs. código | Agentes de exploración (solo lectura) | Matriz revisada con evidencias archivo:línea |
| Implementación por áreas | 5 agentes programadores con archivos disjuntos | Se rechazó su propuesta de "peor circuito global" para `/health` y se tiparon los nulos en lugar de un cast |
| Auditoría de rutas | Test automatizado (no checklist de IA) | 0 rutas desprotegidas; 2 entradas públicas añadidas tras revisarlas una por una |
| Game day | Ejecutado y observado en vivo | Se separó lo verificado de lo que queda como hipótesis (`GAME-DAY.md`) |
