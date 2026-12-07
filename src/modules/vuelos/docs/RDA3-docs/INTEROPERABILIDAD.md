# Interoperabilidad (Semana 12) — Vuelos

Fecha: 2026-12-07 · Plan: `docs/planes/2026-12-07-rda3-semanas-12-16.md` (sección A).

## Los tres niveles en este sistema

| Nivel | Qué garantiza | Dónde está |
|---|---|---|
| Técnico | Los sistemas se conectan | HTTP/REST (`/api/v1`, `/api/v2`), gRPC de stock (`src/proto/inventory.proto`), AMQP (RabbitMQ), GraphQL `/graphql` |
| Sintáctico | Ambos parsean el mismo formato | OpenAPI (`contracts/*.yaml`), JSON Schema de eventos (`contracts/eventos/`), CloudEvents v2, `application/problem+json` |
| Semántico | El dato significa lo mismo para ambos | **JSON-LD schema.org** (`Flight`, `Offer`, `FlightReservation`), HAL para la navegación, la capa `v2/` como anticorrupción con el contrato de Booking |

## Negociación de contenido (`Accept`)

La URI identifica el recurso; el formato se elige con `Accept`. Sin `application/ld+json` ni
`application/hal+json` la respuesta JSON es **la misma de siempre** (v1 no cambia). Con ld/hal se añade
`Vary: Accept`.

| Ruta | `application/ld+json` | `application/hal+json` |
|---|---|---|
| `GET /api/v1/disponibilidad` | `ItemList` de `Flight` con `offers` (`Offer`, `price`, `priceCurrency: "USD"`) | `_embedded.itinerarios` + `_links.self` y enlace a las tarifas de cada uno |
| `GET /api/v1/itinerarios/{id}/tarifas` | `ItemList` de `Offer` | `_embedded.tarifas` + `_links` |
| `GET /api/v1/web/ordenes/{numero}` | `FlightReservation` (estándar de reservas aéreas de schema.org) | la orden con `_links.self` y un enlace por acción |

```bash
curl -H "Accept: application/ld+json" "http://localhost:3000/api/v1/disponibilidad?origin=UIO&destination=GYE&outbound=2026-12-10&trip=OW&adt=1"
curl -H "Accept: application/hal+json" "http://localhost:3000/api/v1/disponibilidad?origin=UIO&destination=GYE&outbound=2026-12-10&trip=OW&adt=1"
```

## Funciones de transformación (modelo interno → estándar)

`src/modules/vuelos/ecommerce/interop/representaciones.ts`, funciones puras:

- `negociar(accept)` → `'json' | 'ld' | 'hal'` (respeta `q`).
- `itinerarioAJsonLd`, `disponibilidadAJsonLd`, `tarifasAJsonLd`: dinero en minor units → `price` decimal con `precioDecimal`.
- `ordenAFlightReservation`: `reservationNumber`, PNR, `reservationStatus` (`ReservationConfirmed`/`Cancelled`/`Pending`) y un `Flight` por tramo. **Sin nombres, documentos, contacto ni pago**: los datos personales están cifrados y no salen en una representación pública.
- `recursoAHal`, `listaAHal`, `disponibilidadAHal`, `tarifasAHal`, `ordenAHal`.

## Garantía de formato en el tiempo

`representaciones.spec.ts` valida cada representación con JSON Schema (ajv) y comprueba `@context`,
`@type`, `priceCurrency`, `_links.self` y la ausencia de datos personales. Un cambio de código que rompa el
formato falla en CI (lo que el libro llama "declarar cumplimiento sin test").

## Decisión razonada: cuándo un estándar externo aporta valor

- **Sí**: schema.org `Flight`/`FlightReservation` es lo que motores de búsqueda y clientes de correo ya
  entienden para vuelos; HAL lo consumen clientes genéricos de hipervínculos. Cuestan poco (funciones
  puras sobre las vistas existentes) y no cambian la respuesta por defecto.
- **No (por ahora)**: IATA NDC completo o un modelo canónico de todo el ecosistema. Con un solo socio de
  reservas (Booking) el contrato v2 ya actúa como modelo de intercambio y `v2/` como capa anticorrupción;
  un canónico N×N resuelve un problema de escala que no tenemos (libro, 12.4).
