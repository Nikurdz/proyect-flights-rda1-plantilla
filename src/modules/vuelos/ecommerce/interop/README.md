# ecommerce/interop — representaciones interoperables (RDA3, semana 12)

## Qué hay aquí

| Archivo | Qué hace |
|---|---|
| `representaciones.ts` | `negociar(accept)` → `json` / `ld` / `hal`; JSON-LD schema.org (`Flight`, `Offer`, `FlightReservation` sin datos personales) y HAL (`_links`, `_embedded`) |
| `representaciones.spec.ts` | 16 pruebas, incluidas las de formato con JSON Schema (ajv) |

## Cómo se conecta

- Lo usan `GET /disponibilidad`, `GET /itinerarios/{id}/tarifas` ([catalogo](../catalogo/README.md)) y `GET /web/ordenes/{n}` ([bff](../bff/README.md)) con `Vary: Accept`.
- Sin `Accept: application/ld+json` o `application/hal+json` la respuesta JSON no cambia: los clientes y Booking no se ven afectados.
- Detalle: [INTEROPERABILIDAD.md](../../../../../docs/RDA3/INTEROPERABILIDAD.md).

← Volver a [ecommerce](../README.md)
