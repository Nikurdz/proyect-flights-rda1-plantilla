# Guía de defensa — Reto 3 (Semana 16)

Estructura del libro (16.5): arquitectura 2-3 min · demo del flujo completo 5 min · fallo controlado 3 min ·
preguntas 5-10 min.

## Preparación (local, antes de presentar)

```powershell
docker compose --profile observabilidad up -d
```
```powershell
npm run start:dev
```
Con `.env`: `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318`, `CHAOS_ENABLED=true`,
`CHAOS_FAIL_RATE=0.4`, `CHAOS_TARGETS=booking-stock,estado-vuelo` (nunca en producción: la config lo rechaza).
App Flutter web compilada con `--dart-define=SEND_TRACEPARENT=true` (preview `flutter-web`, puerto 5180).
Jaeger: `http://localhost:16686`.

## 1. Arquitectura (por qué cada pieza está donde está)

- REST v1 para el cliente web/móvil (simple, cacheable); REST v2 + OAuth2 para Booking; gRPC para el stock
  si Booking lo pide; GraphQL como agregador; RabbitMQ para eventos (con entrega en proceso si cae).
- Kong al frente solo para el tráfico externo; la saga de compra corre dentro del proceso, sin pasar por el
  gateway (libro 16.1, ejercicio resuelto).
- Síncrono: buscar, ver tarifas. Asíncrono: lo que pasa después de emitir (notificaciones, auditoría, webhooks).

## 2. Demo del flujo completo

Buscar UIO→GYE en la app Flutter → elegir tarifa → pasajeros → facturación → condiciones → pagar con
la tarjeta de prueba → confirmación con QR. En Jaeger, servicio `vuelos-api`, operación
`POST /api/v1/ofertas/:id/compra`: una sola traza cuyo padre es el span enviado por la app, con
`compra.saga`, `AUTORIZAR_PAGO`, `EMITIR_ORDEN`, `CAPTURAR_PAGO`, `ANUNCIAR_EMISION` y los `publish` de eventos.

## 3. Fallo controlado

- Apagar el sustituto de Booking: el log del push de stock muestra `ECONNREFUSED`; `GET /api/v1/admin/caos/estado`
  pasa `booking-stock` a `ABIERTO`; `/api/v2/vuelos/health` dice `OPEN`. Encenderlo: drena y vuelve a `CLOSED`.
- `GET /api/v1/web/ordenes/{n}` repetido: algunas respuestas traen `degradado: true` y la orden sigue visible.
- En la app: con la red cortada a mitad del pago, el botón muestra "Reintentando el pago (intento n)…" y
  reutiliza la misma `Idempotency-Key`.

## 4. Preguntas probables (y respuesta corta)

| Pregunta | Respuesta |
|---|---|
| ¿Qué pasa si apagan RabbitMQ ahora? | Los eventos se entregan en proceso; lo vimos en el game day. El broker no tiene réplica: sigue siendo un punto único del lado asíncrono (libro 16.2). |
| ¿Qué pasa si apagan Postgres? | La API responde 503 y `/health` lo reporta; **no lo probamos en vivo** (hipótesis declarada en `GAME-DAY.md`). |
| ¿Por qué el ESB no es más lento? | Es un router en proceso, sin salto de red; medido p50 3.7 ms en ambos. |
| ¿Un reintento puede cobrar dos veces? | No: misma `Idempotency-Key` por intento de compra; el servidor reproduce el resultado guardado. |
| ¿Y si expira el JWT a mitad de la compra? | La app no la marca como fallida: ofrece recuperar la orden; la saga ya está persistida en el servidor. |
| ¿Hay rutas de depuración expuestas? | Un test recorre las 144 rutas y falla si hay `debug` o una escritura sin guard. |
| ¿Por qué opossum y no Cockatiel? | Ya era dependencia; ofrece los mismos estados (cerrado/abierto/semiabierto). Retry y bulkhead son nuestros, probados. |
| ¿Datos personales en las trazas? | Una lista blanca de atributos descarta todo lo que no sea id, código, cantidad o minor units. |

Evidencias: `CUMPLIMIENTO-SEMANAS-12-16.md`, `GAME-DAY.md`, `ESB-VS-DIRECTO.md`,
`INTEGRACION-DE-DATOS.md`, `INTEROPERABILIDAD.md`.
