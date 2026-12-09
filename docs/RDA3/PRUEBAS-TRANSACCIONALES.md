# Pruebas transaccionales después de RDA3

Fecha: 2026-12-07. Objetivo: comprobar que los cambios de RDA3 (resiliencia, reintentos en los clientes,
trazas, negociación de contenido) no rompen la atomicidad, la idempotencia ni el inventario.

## 1. Suites de integración (Postgres real, `booking_test`)

`ecommerce`, `vuelos`, `hold-reholding`, `postventa`, `v2`, `stock-http`, `bff`, `superficie-rutas`,
`booking-plan`: **9 suites, 165 tests, todos en verde**. Cubren la saga de compra con compensación
(`ISSUANCE_FAILED_COMPENSATED` → `FALLIDA_COMPENSADA`, autorización anulada), reservas paralelas de un
mismo hold, inventario nunca sobrevendido, replay idempotente, propiedad de los recursos y posventa
(equipaje, cambio de fecha, cancelación con reembolso). La suite completa del backend: 72 suites, 658 tests.

## 2. Concurrencia en vivo (API local, base desechable `vuelos_rda3`)

| Escenario | Respuestas | Estado en la base |
|---|---|---|
| A. 10 compras concurrentes, misma `Idempotency-Key` | 1 × 201, 9 × 409 (petición en curso) | 1 orden `EMITIDA`, 1 pago `CAPTURADO`, un solo número de orden |
| B. 10 compras concurrentes, claves distintas, misma oferta | 1 × 201, 9 × 409 | 1 orden `EMITIDA`, 1 pago `CAPTURADO` (la oferta se bloquea para el pago) |
| C. Dos ofertas eligen el mismo asiento (23F) a la vez | 200 / 409 `SEAT_TAKEN` al guardar pasajeros | el ganador compra (201 `EMITIDA`); 23F vendido una sola vez |
| D. Últimos 2 asientos de BOG-SCL LA1500 (2026-12-12): 10 ofertas concurrentes de 1 adulto | 2 × 201, 8 × 409 `SEAT_TAKEN` | asientos 2 → 0; ningún vuelo con inventario fuera de rango |
| E1. Pago rechazado (`tok_declined`) | 402 `PAYMENT_DECLINED` | sin orden, pago `RECHAZADO`, inventario intacto (el hold sigue para reintentar) |
| E2. Autoriza pero falla la captura (`tok_visa_capture_fail`) | 201 `EMITIDA` | pago `CAPTURA_PENDIENTE` tras 3 intentos; la reconciliación lo reintenta (con esta tarjeta de prueba la pasarela simulada lo rechaza siempre, así que queda pendiente: no hay doble cobro ni se pierde la orden) |

Los clientes ahora reintentan solos: el escenario A es exactamente lo que harían con una red intermitente
(misma clave en cada intento), y el servidor sigue dando una sola orden.

## 3. Invariantes en la base (deben ser 0)

| Invariante | Violaciones |
|---|---|
| Más de una orden `EMITIDA` por oferta | 0 |
| Más de un pago `CAPTURADO` por orden | 0 |
| Un asiento vendido dos veces en un vuelo | 0 |
| Inventario < 0 o > capacidad | 0 |
| Orden `EMITIDA` sin booking | 0 |
| Booking `CONFIRMED` sin pasajeros | 0 |

El script de la prueba en vivo es de uso local (no se versiona); los escenarios están cubiertos en
forma permanente por las suites de integración citadas.
