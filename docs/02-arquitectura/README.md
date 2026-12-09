# docs/02-arquitectura — arquitectura y modelo de datos

## Qué hay aquí

| Archivo | Qué es |
|---|---|
| [ARQUITECTURA-CAPAS.md](ARQUITECTURA-CAPAS.md) | ESB interno, bus RabbitMQ, gateway GraphQL, logs |
| [ARQUITECTURA-EVENTOS.md](ARQUITECTURA-EVENTOS.md) | SOA/EDA, catálogo de eventos y webhooks |
| [MODELO-DE-DATOS.md](MODELO-DE-DATOS.md) | Diagrama ER, tablas y llaves foráneas. **Generado** con `npm run docs:modelo`; no se edita |
| [DESPLIEGUE-NORMALIZACION.md](DESPLIEGUE-NORMALIZACION.md) | Despliegue y migración a 3FN (`NormalizeSchema`, de un solo sentido) |
| [arquitectura-completa-vuelos.svg](arquitectura-completa-vuelos.svg) · [.mermaid](arquitectura-completa-vuelos.mermaid) · [-HD.png](arquitectura-completa-vuelos-HD.png) | Diagrama general de la arquitectura |

## Cómo se conecta

- El modelo sale de las entidades TypeORM (`src/modules/vuelos/**/entities`) con `scripts/export-modelo-datos.ts`.
- Lo añadido en RDA3 (interoperabilidad, resiliencia, trazas) está en [RDA3/](../RDA3/README.md); la arquitectura de capas no cambió.

← Volver a [docs/README.md](../README.md)
