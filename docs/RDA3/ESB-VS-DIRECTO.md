# ESB vs flujo directo (Semana 13) — Vuelos

Fecha: 2026-12-07 · Plan: `docs/planes/2026-12-07-rda3-semanas-12-16.md` (sección B).

## El mismo caso de uso por los dos caminos

Caso: **estado de un vuelo** (solo Vuelos).

| Flujo | Ruta | Código |
|---|---|---|
| Directo | `GET /api/v1/flights/{flightNumber}/status` (REST v1) | `vuelos.controller.ts` → `FlightStatusService.getStatus`; medido como `DIRECTO vuelos.estado` |
| Orquestado (ESB) | GraphQL `estadoVuelo(flightNumber, date)` → `EsbRouter` ruta `vuelos.estado` | `gateway/gateway.resolver.ts` → `gateway.service.ts` → mismo servicio; medido como `ESB vuelos.estado` |

Los dos llaman al mismo servicio con las mismas validaciones (`FlightStatusParamDto`/`QueryDto`): la
comparación es justa.

## Latencia medida (no teórica)

`npm run comparar:esb` (N=50 secuenciales + 3 de calentamiento, API local, vuelo LA2500 2026-12-08), 2026-12-07:

| Flujo | N | p50 (ms) | p95 (ms) | media (ms) | máx (ms) |
|---|---|---|---|---|---|
| DIRECTO (REST v1) | 50 | 3.7 | 5.6 | 4.0 | 9.1 |
| ESB (GraphQL → vuelos.estado) | 50 | 3.7 | 5.5 | 4.0 | 8.4 |

**Lectura:** nuestro ESB es un **router en proceso** (`EsbRouter`), no un bus en otro servidor: no añade un
salto de red, y el costo de analizar la consulta GraphQL queda dentro del ruido. El sobrecosto típico de un
ESB (MuleSoft/WSO2, libro 13.3) viene del salto de red, la transformación de mensajes y el punto único por el
que pasa todo; aquí elegimos tener la mediación (nombres de operación, métricas, saga con compensación)
sin pagar ese salto. Si el ESB viviera en otro contenedor, la diferencia sería al menos un RTT por llamada.

## ¿Qué pasa si se apaga cada pieza?

| Se apaga | Flujo directo | Flujo ESB |
|---|---|---|
| El orquestador (GraphQL/`EsbRouter`) | Sigue funcionando: no pasa por él | Cae la consulta: el orquestador es punto único para todo lo que lo usa |
| El servicio de estado de vuelo | Cae esa ruta | Cae igual (el ESB no lo sustituye) |
| La base de datos | Cae | Cae |

Por eso las rutas que consume el móvil para comprar siguen siendo REST directas, y el ESB/GraphQL se usa
como capa de agregación para pantallas que combinan datos (Aggregator).

## Aggregator (combina ≥ 2 fuentes en una respuesta)

`GET /api/v1/web/ordenes/{numero}` (`ecommerce/bff/bff-ordenes.service.ts`): orden + estado actual de
cada vuelo + factura + acciones. Si el estado de vuelo falla o tarda más de 1,5 s, la orden se devuelve
igual con `degradado: true` (ver `GAME-DAY.md`).

## Cuándo usar cada uno (decisión del equipo)

- **Directo** para operaciones transaccionales y de alto volumen del cliente (búsqueda, compra, check-in):
  menos piezas en el camino crítico.
- **ESB/orquestador** donde hay que coordinar pasos con compensación (sagas) o agregar fuentes para una
  vista; con reglas de negocio en los servicios, nunca en el router (evita el "mini-monolito").
- **Migración Strangler Fig**: el v2 para Booking (`/api/v2`) convive con v1 y reutiliza los mismos
  servicios; se puede mover tráfico ruta por ruta sin reescribir de golpe.
