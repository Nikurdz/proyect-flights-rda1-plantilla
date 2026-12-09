# Mini game day (Semana 15) — Vuelos

Fecha: 2026-12-07, entorno **local** (blast radius mínimo: base desechable `vuelos_rda3`, nunca Azure).
Plan: `docs/planes/2026-12-07-rda3-semanas-12-16.md` (sección D).

## Mecanismos ejercitados

| Patrón | Implementación |
|---|---|
| Retry + backoff exponencial con jitter | `common/resiliencia.ts` `conReintento` (solo operaciones idempotentes: el stock a Booking es absoluto) |
| Circuit breaker por destino | `common/circuitos.ts` (opossum; equivalente a Cockatiel del libro): `booking-stock`, `webhook:<host>` |
| Bulkhead | `Bulkhead` por destino: stock 8 + cola 16; webhooks 2 por host + cola 20 |
| Fallback explícito | `GET /web/ordenes/{n}`: `estadoVuelo: null`, `degradado: true`, `motivo` |
| DLQ con alerta | RabbitMQ `q.dead_letter` (`dlq.alerta`) y webhooks `DEAD` (`webhook.dead.alerta`, gauge `vuelos_webhooks_dead`) |
| Inyección de caos | `CHAOS_ENABLED/FAIL_RATE/LATENCY_MS/TARGETS` (rechazado en producción); `GET /admin/caos/estado`, `/admin/caos/flaky` |

Configuración del experimento: `CHAOS_ENABLED=true`, `CHAOS_FAIL_RATE=0.4`, `CHAOS_TARGETS=booking-stock,estado-vuelo`,
`BOOKING_STOCK_URL` = un sustituto local de Booking, `RABBITMQ_URL` apuntando a un puerto cerrado,
`STOCK_PUSH_HORIZON_DAYS=3`, OpenTelemetry → Jaeger local.

## Bitácora (lo que se apagó, cuánto, y qué lo sostuvo)

| Hora | Experimento | Observado | Patrón que lo sostuvo |
|---|---|---|---|
| 12:43 | Broker RabbitMQ caído desde el arranque | `RabbitMQ is not available; events stay in process. Retrying in 15 s.` La compra y los eventos siguieron funcionando | Entrega en proceso (fallback del transporte) |
| 12:43 | 40 % de fallos inyectados en el push de stock | 413 actualizaciones: **384 enviadas (93 %)**, 29 fallidas tras 3 intentos (esperado 0,4³ ≈ 6,4 %); circuito `CERRADO` | Retry con backoff + jitter |
| 12:44–12:45 | Booking apagado de verdad (`ECONNREFUSED`) | 3 rondas fallidas; a las **12:45:31** circuito `booking-stock` **ABIERTO**; `/api/v2/vuelos/health` → `circuit_breaker_estado: "OPEN"` | Circuit breaker (deja de golpear un destino caído) |
| 12:46–12:47 | Booking de vuelta | Ronda 12:46:02: 17 enviadas; 12:46:30: 8; 12:47:01: 4/4 → pendientes drenados; `/health` → `CLOSED` | Half-open → cerrado; reintento en la siguiente sincronización |
| 12:48 | 40 % de fallos en el estado de vuelo de la vista de orden | 20 lecturas de `/web/ordenes/ORD-8WXT7YHSHV`: **7 degradadas (35 %)** con `200`, `degradado: true`, `motivo: ESTADO_VUELO_NO_DISPONIBLE`; 13 completas sin el campo; ningún 5xx | Fallback explícito (nunca un valor ambiguo) |
| 12:49 | Compra real desde la app Flutter web con caos activo | Orden `ORD-F7TW5ZGVWP` emitida; traza única en Jaeger (237 spans) | La compra no depende de los destinos con caos |

## Lo verificado con los propios ojos vs. lo que queda como hipótesis

- **Verificado**: todo lo de la tabla; además, en tests: el bulkhead rechaza por encima de su capacidad
  (`resiliencia.spec.ts`), el circuito pasa a half-open (`circuitos.spec.ts`), la misma `Idempotency-Key`
  no duplica una compra (`ecommerce.integration.spec.ts`), un suscriptor de webhook caído no abre el
  `/health` (`health-v2.service.spec.ts`).
- **Hipótesis no probada en vivo**: un suscriptor de webhook caído durante horas hasta `DEAD` (el calendario
  1m/5m/30m/2h/6h se prueba con reloj simulado en `postventa.integration.spec.ts`); un apagado real de
  Postgres (la API respondería 503 en `/health`, pero no lo ejecutamos).

## Hallazgo del game day

El circuito de webhooks usa reloj real y abría antes de que una entrega llegara a `DEAD` en los tests que
simulan horas: se corrigió el aislamiento (`circuitos.limpiar()` entre rondas) y se documentó que, con el
circuito abierto, una entrega se pospone 30 s **sin consumir intento** (no muere por estar el circuito
abierto).
