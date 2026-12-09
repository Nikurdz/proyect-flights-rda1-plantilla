# Plan de implementación: spans de OpenTelemetry en la compra de vuelo

- **Fecha:** 2026-11-18
- **Agente:** Claude Code Desktop
- **Área:** backend/BD
- **Rama:** `vuelos`
- **Estado:** implementado (2026-12-07, dentro de `2026-12-07-rda3-semanas-12-16.md`): Jaeger local por perfil `observabilidad`; Azure sin cambios.

## Objetivo

Diferenciar, dentro del span HTTP de `POST /api/v1/ofertas/:id/compra`, cada paso de la compra (precondiciones, revalidar, autorizar, emitir, capturar, anunciar, compensar) y continuar el trace a través de RabbitMQ con `traceparent`. Cubre el tema 10 de la guía (`docs/RDA2/MAPEO-GUIA-RDA2.md:33`: «OpenTelemetry + Jaeger, `traceparent` en mensajes AMQP»), que hoy figura en «Semanas 8–11 — fuera de esta ronda» como «a decidir» y en las auditorías RETO 2 como «No implementado».

## Alcance

- Incluye:
  - SDK de OpenTelemetry (`tracing.ts`) con auto-instrumentación HTTP, Express/Nest, `pg` y `amqplib`; desactivado si no hay `OTEL_EXPORTER_OTLP_ENDPOINT`.
  - Spans manuales en `ComprasService` con los mismos nombres que los pasos de `auditoria_saga_pasos`.
  - Span PRODUCER en `DomainEventBus.publish`, `traceparent` en los headers AMQP y span CONSUMER en `RabbitMqTransport.alRecibir`.
  - Restaurar el `correlationId` del evento en los consumidores del broker (hoy `'no-correlation'`).
  - `trace_id`/`span_id` en cada línea de Winston.
  - Jaeger como perfil opcional de `docker-compose.yml` (local).
- No incluye:
  - Métricas OTel (los contadores de `common/runtime-metrics.ts` se quedan como están; no duplicar).
  - ELK, Grafana, Prometheus.
  - Spans en otras sagas (reservas externas, posventa): se añaden después con el mismo helper.
  - Despliegue de un backend de trazas en Azure (decisión abierta).

## Contexto y referencias

Estado verificado por lectura de código (números de línea de `ecommerce/ordenes/compras.service.ts`):

- No hay OpenTelemetry: `package.json` no trae ningún `@opentelemetry/*`; ningún compose, Dockerfile ni `deploy/` menciona Jaeger u otel-collector.
- Trazabilidad actual: `correlationId` por AsyncLocalStorage (`common/correlation.ts`), logs Winston JSON (`common/winston-logger.ts:68`), pasos de saga en `auditoria_saga_pasos` vía `SagasRegistroService`.
- La validación del DTO la hace el `ValidationPipe` global (`main.ts:47-53`) antes del controller: no se puede envolver con un span manual (queda dentro del span HTTP automático).
- Flujo de la compra: `comprar` → `assertWithinLimit` (:80) → `saga()` (:88; reanuda si ya hay orden, :90-100) → `cargarVigente`/`requerirActivo`/`validarMedio` (:103-105) → `bloquearParaPago` (:111) → `revalidarBloqueada` + `verificarAsientos` + paso `REVALIDAR_PRECIO` (:123-126) → `cobrarYEmitir` (:141): `pagos.autorizar` (:146-154) → transacción de emisión (:175-183, cinco escrituras) → `announceConfirmed` (:191) → `pagos.capturar` (:192) → `publicarEmision` (:194) → finalizar `COMPLETADA` (:196). Compensación en `compensar` (:231): `ANULAR_PAGO` (:240), `REGISTRAR_ORDEN_FALLIDA` (:242).
- `DomainEventBus.publish` (`common/domain-event-bus.ts:60-94`) valida con ajv y pasa el evento a `RabbitMqTransport.publicar` (`esb/rabbitmq.transport.ts:91-100`) si hay `RABBITMQ_URL`; si el broker falla, entrega en proceso.
- `publicar` solo envía el header `x-retries` (:97); el `correlationId` viaja dentro del cuerpo JSON. `alRecibir` (:155) llama a `despachar` (:169) sin `runWithCorrelation`.
- `topologia.spec.ts:15-20` extrae los pasos de saga con la regex `/traza\.paso\('([A-Z_]+)'/g` sobre `compras.service.ts` y exige cada uno en `PASOS_SAGA` (`topologia.ts:86-95`). Un span con el mismo nombre no lo afecta.

### Árbol de spans

Todos cuelgan del span HTTP automático.

```
POST /api/v1/ofertas/:id/compra            (auto)
└ compra.saga                              INTERNAL  saga() :88
  ├ compra.limite_intentos                 assertWithinLimit :80
  ├ compra.precondiciones                  :103-105
  ├ compra.bloquear_oferta                 :111
  ├ REVALIDAR_PRECIO                       :123-126
  ├ AUTORIZAR_PAGO                         :146-154
  ├ EMITIR_ORDEN                           transacción :175-183
  │   ├ orden.crear_pagada
  │   ├ booking.crear                      createBookingWithin
  │   ├ orden.marcar_emitida
  │   ├ factura.emitir
  │   └ (db.* automáticos de pg)
  ├ CAPTURAR_PAGO                          :192
  ├ ANUNCIAR_EMISION                       :194
  │   └ OrdenEmitida publish               PRODUCER, en DomainEventBus.publish
  └ compensación (solo si falla)
      ├ ANULAR_PAGO                        :240
      └ REGISTRAR_ORDEN_FALLIDA            :242
```

### Atributos

Regla: solo ids, códigos, cantidades y minor units. Nunca nombres, documentos, e-mail, token de pago ni contacto (están cifrados y no deben salir a un backend de trazas).

| Span | Atributos |
|---|---|
| HTTP (con `trace.getActiveSpan()`) | `app.correlation_id`, `app.actor.tipo` (CUSTOMER/GUEST/PARTNER/ADMIN), `compra.oferta_id`, `compra.idempotency_key`, `compra.idempotente_replay` |
| `compra.saga` | `compra.saga_id`, `compra.resultado` (`COMPLETADA`/`FALLIDA`/`COMPENSADA`), `compra.reanudada`, `compra.orden_numero`, `compra.pnr` |
| precondiciones / bloqueo / `REVALIDAR_PRECIO` | `compra.moneda`, `compra.total_minor`, `compra.pasajeros.{adt,yth,chd,inf}`, `compra.tramos`, `compra.asientos_elegidos` (cantidad), `compra.precio_cambio`; en fallo `error.code` (p. ej. `SEAT_TAKEN`) |
| `AUTORIZAR_PAGO` / `CAPTURAR_PAGO` | `pago.id`, `pago.estado`, `pago.metodo`, `pago.cuotas`, `pago.rechazo.codigo` (402), `pago.pasarela` = `simulada` |
| `EMITIR_ORDEN` | `db.system` = `postgresql`, `emision.tiene_factura`, `emision.billetes`; un fallo es `recordException` + `ERROR` |
| publish (mensajería) | `messaging.system` = `rabbitmq`, `messaging.destination.name` = `booking.events`, `messaging.rabbitmq.destination.routing_key` (cola de `colaDe`), `messaging.message.id` = `event.id`, `messaging.message.conversation_id` = `correlationId`, `evento.tipo`, `evento.entrega` (`broker`/`en_proceso`) |

## Cambios previstos

| Archivo / módulo | Cambio |
|------------------|--------|
| `package.json` | `@opentelemetry/api`, `sdk-node`, `auto-instrumentations-node` (solo http, express, nestjs-core, pg, amqplib, winston), `exporter-trace-otlp-http` |
| `src/tracing.ts` (nuevo) | arranque del SDK, servicio `vuelos-api`, no-op sin `OTEL_EXPORTER_OTLP_ENDPOINT`, ignora `GET /api/v1/health*` |
| `src/main.ts` | `import './tracing'` en la primera línea (cambio en archivo compartido, mínimo) |
| `vuelos/common/tracing.ts` (nuevo) | `conSpan(nombre, opts, fn)` (ver esbozo) y helpers de atributos con lista blanca |
| `vuelos/ecommerce/ordenes/compras.service.ts` | spans del árbol; `traza.paso('…')` se mantiene literal junto al span (ver Riesgos) |
| `vuelos/common/domain-event-bus.ts` | span PRODUCER en `publish` |
| `vuelos/esb/rabbitmq.transport.ts` | `propagation.inject` en `headers` de `publicar` (:97); `propagation.extract` + span CONSUMER + `runWithCorrelation(event.correlationId)` en `alRecibir` (:155-192) |
| `vuelos/common/winston-logger.ts` | `trace_id`/`span_id` en cada línea (:68) |
| `vuelos/common/vuelos-config.ts` | validar `OTEL_*` |
| `docker-compose.yml` | servicio `jaeger` bajo un perfil `tracing` (un `docker compose up -d` sigue levantando solo Postgres) |
| `.env.example`, `CLAUDE.md`, `docs/RDA2/MAPEO-GUIA-RDA2.md` | variables nuevas y estado del tema 10 |

Esbozo del helper:

```ts
import { trace, SpanKind, SpanStatusCode, Span } from '@opentelemetry/api';
const tracer = trace.getTracer('vuelos-api');

export function conSpan<T>(
  nombre: string,
  opts: { kind?: SpanKind; attrs?: Record<string, string | number | boolean> },
  fn: (span: Span) => Promise<T> | T,
): Promise<T> {
  return tracer.startActiveSpan(nombre, { kind: opts.kind ?? SpanKind.INTERNAL, attributes: opts.attrs }, async (span) => {
    try {
      return await fn(span);
    } catch (e) {
      span.recordException(e as Error);
      span.setStatus({ code: SpanStatusCode.ERROR });
      throw e;
    } finally {
      span.end();
    }
  });
}
```

## Impacto en la API / contrato

Ninguno. Ni rutas, ni esquemas OpenAPI, ni esquemas de eventos: `traceparent` va en los headers AMQP, no en el cuerpo, así que `contract:events:check` no cambia.

## Pasos

1. Decidir el backend de trazas (ver abajo).
2. Dependencias + `src/tracing.ts` + import en `main.ts`; comprobar que sin `OTEL_EXPORTER_OTLP_ENDPOINT` el arranque, `npm test` y la imagen de Azure no cambian.
3. `common/tracing.ts` con `conSpan` y lista blanca de atributos + test unitario (un atributo fuera de la lista no se emite).
4. Spans en `ComprasService` según el árbol.
5. PRODUCER/CONSUMER y `traceparent` en `DomainEventBus` y `RabbitMqTransport`; `runWithCorrelation` en `alRecibir`.
6. `trace_id`/`span_id` en Winston.
7. Jaeger en compose (perfil `tracing`) y prueba manual con `docker-compose.microservicios.yml` (el trace debe continuar en `auditoria`, `notificaciones` y `webhooks`).
8. Documentación: `.env.example`, `CLAUDE.md`, `MAPEO-GUIA-RDA2.md`.

## Riesgos y decisiones abiertas

- **Backend de trazas (decisión del equipo):** Jaeger local con compose (propuesto, suficiente para la demo) u OTLP a un servicio externo. En Azure, con una sola réplica, `RETO-2-CORTO.md:185` ya dice «Con una réplica no se justifica»: propuesta = no desplegar backend en Azure y dejar el SDK apagado allí.
- **`topologia.spec.ts` puede pasar en vacío:** solo ve llamadas literales `traza.paso('X'` dentro de `compras.service.ts`. Si se crea un helper que registre span y paso a la vez (`pasoTraza('EMITIR_ORDEN', …)`), el test deja de ver ese paso sin fallar. Decisión: no envolver `traza.paso`; el span se abre al lado con el mismo nombre. Un paso nuevo exige su entrada en `PASOS_SAGA` (`topologia.ts:86`).
- **Fallo de `publicarEmision` después de capturar (hallado al revisar, independiente de OTel):** `publicarEmision` (:194) no está en un try local. Si lanza (por ejemplo `rechazarPayload` en `EVENT_SCHEMA_MODE=strict`, `domain-event-bus.ts:67-68`, o un fallo de `ordenes.vista` :207), el catch externo de `saga()` (:128-138) registra `INTERRUMPIDA` y finaliza la saga `FALLIDA` sobre una orden `EMITIDA` con el pago `CAPTURADO`, y el cliente recibe un error. Un reintento con la misma clave lo recupera por el camino de orden existente (:90-100) y el reconciliador re-anuncia la orden. `announceConfirmed` (:191) tiene el mismo patrón antes de capturar. Propuesta: plan aparte que capture el error de anuncio (log + paso `ANUNCIAR_EMISION` en `ERROR`, dejarlo al reconciliador) y responda 201. No se mezcla con este plan.
- **Datos personales:** un atributo mal elegido saca datos cifrados a un backend externo. Mitigación: lista blanca en `common/tracing.ts` y test.
- **Coste en arranque/memoria** de la auto-instrumentación: limitar las instrumentaciones a las listadas.

## Dashboard de Grafana: salud del flujo «Crear pedido»

Propuesta de 5 paneles para monitorear en producción la saga de 4 microservicios. Se asume Pedido → Inventario → Pago → Notificación sobre RabbitMQ (por confirmar los servicios reales). Los nombres siguen la convención de Prometheus. **(C)** = métrica personalizada que hay que definir en el código; el resto sale de la auto-instrumentación o de exporters estándar. Hoy el repositorio no emite ninguna métrica OTel.

### 1. Tasa de éxito de la saga (stat / time series)

- Métrica **(C)**: `pedido_saga_total{resultado="completada|fallida|compensada"}` (counter).
- PromQL: `sum(rate(pedido_saga_total{resultado="completada"}[5m])) / sum(rate(pedido_saga_total[5m]))`
- Alerta: menos de 98 % durante 10 min.
- Es el indicador principal. Si sube `compensada`, falla un paso intermedio.

### 2. Latencia extremo a extremo (time series p50/p95/p99)

- Métrica: `http_server_request_duration_seconds_bucket{http_route="/pedidos", http_request_method="POST"}` (histograma estándar de la instrumentación HTTP).
- PromQL: `histogram_quantile(0.95, sum by (le) (rate(http_server_request_duration_seconds_bucket{http_route="/pedidos"}[5m])))`
- Alerta: p95 mayor a 1 s.
- Es lo que ve el cliente. Los spans de este plan permiten bajar luego al paso lento.

### 3. Duración por paso de la saga (heatmap / barras apiladas)

- Métrica **(C)**: `pedido_saga_paso_duration_seconds_bucket{paso="reservar_inventario|autorizar_pago|emitir_orden|notificar"}`.
- PromQL: `histogram_quantile(0.95, sum by (le, paso) (rate(pedido_saga_paso_duration_seconds_bucket[5m])))`
- Dice qué microservicio es el cuello de botella.

### 4. Profundidad de colas y dead letter (time series)

- Métricas (plugin `rabbitmq_prometheus`): `rabbitmq_queue_messages_ready`, `rabbitmq_queue_messages_unacked` y `rabbitmq_queue_messages_ready{queue="dead_letter"}`.
- PromQL: `sum by (queue) (rabbitmq_queue_messages_ready)`
- Alertas: DLQ mayor a 0 durante 5 min; crecimiento sostenido de `ready` en cualquier cola.
- Es la señal visible cuando un consumidor cae o el broker pierde mensajes.

### 5. Errores y compensaciones (time series apilado por causa)

- Métricas: `http_server_request_duration_seconds_count{http_response_status_code=~"5.."}` y **(C)** `pedido_saga_compensaciones_total{causa="pago_rechazado|sin_stock|timeout"}`.
- PromQL: `sum by (causa) (rate(pedido_saga_compensaciones_total[5m]))`
- Separa fallos de negocio (pago rechazado, sin stock) de fallos técnicos (timeout).

### Opcional: saturación

`nodejs_eventloop_lag_seconds` (`prom-client`) y `db_client_connection_count` (pool de base de datos).

### Notas de implementación

- Etiquetas de baja cardinalidad: nada de `pedido_id` ni `correlation_id` como label; eso va en trazas y logs, enlazado por `trace_id`.
- En este repositorio, los paneles 1, 3 y 5 se alimentarían desde `ComprasService.saga` y `sagasRegistro.paso`, que ya conocen el nombre y la duración de cada paso. Los nombres de los pasos reales (`REVALIDAR_PRECIO`, `AUTORIZAR_PAGO`, `EMITIR_ORDEN`, `CAPTURAR_PAGO`, `ANUNCIAR_EMISION`) sustituirían a los del ejemplo.
- Las colas reales son `q.ordenes.confirmadas`, `q.sagas.compensacion`, `q.general` y `q.dead_letter` (`esb/rabbitmq.transport.ts:10-18`).
- Los contadores de `common/runtime-metrics.ts` se reinician con cada arranque; no usarlos como fuente de estos paneles.

## Verificación

- `npm run build`, `npm run lint` (0 errores), `npm test` sin `OTEL_EXPORTER_OTLP_ENDPOINT` (no cambia nada).
- Integración con `TEST_DATABASE_URL` (compra, compensación, idempotencia): mismos resultados con el SDK activo y con él apagado.
- Manual: `docker compose --profile tracing up -d jaeger`, una compra desde la web; en Jaeger aparece el árbol completo con los atributos de la tabla y ningún dato personal; con `RABBITMQ_URL` el trace continúa en el consumidor y sus logs llevan el `correlationId` de la petición.
- Terminado: los puntos anteriores y el tema 10 de `MAPEO-GUIA-RDA2.md` actualizado.
