# docs — documentación del sistema de Vuelos (RAM Alliance)

Toda la documentación del proyecto está aquí, separada del código. El código no se movió: `src/`, `frontend/`,
`app_flutter/`, `contracts/`, `deploy/`, `docker/` y `scripts/` siguen en la raíz porque Docker, CI, Netlify y Nest
leen esas rutas. Esta carpeta no entra en la imagen de la API (`.dockerignore` excluye `*.md`).

## Qué hay aquí

| Carpeta | Qué contiene |
|---|---|
| [01-requisitos/](01-requisitos/README.md) | SRS del e-commerce (R1 «Compra de vuelo») y levantamiento de requerimientos del núcleo de vuelos |
| [02-arquitectura/](02-arquitectura/README.md) | Capas (ESB, bus, GraphQL), eventos (SOA/EDA), modelo de datos **generado**, despliegue y normalización, diagrama general |
| [03-guias/](03-guias/README.md) | Guía para defender una compra en Swagger |
| [04-equipo/](04-equipo/README.md) | Roles de los agentes y regla de planes, informe y encargo del frontend |
| [RDA1/](RDA1/README.md) | Etapa RDA1: auditorías históricas |
| [RDA2/](RDA2/README.md) | Etapa RDA2 (semanas 6-11): contratos v1/v2, eventos, microservicios, Nielsen, prueba con Booking, auditorías C01-C14 y cuaderno del Reto 2 |
| [RDA3/](RDA3/README.md) | Etapa RDA3 (semanas 12-16, **vigente**): interoperabilidad, ESB vs directo, ETL/CDC, resiliencia y game day, trazas, migración a Flutter, auditoría C15, guía del Reto 3 |
| [planes/](planes/README.md) | Planes de implementación por fecha (uno antes de cada desarrollo, con `PLANTILLA.md`) |

## Orden de lectura recomendado

1. [README principal](../README.md): qué es el sistema, dónde corre y cómo levantarlo.
2. [ARQUITECTURA-CAPAS](02-arquitectura/ARQUITECTURA-CAPAS.md) y el [diagrama general](02-arquitectura/arquitectura-completa-vuelos.svg).
3. [MODELO-DE-DATOS](02-arquitectura/MODELO-DE-DATOS.md) (tablas y llaves foráneas).
4. La etapa vigente: [RDA3/CUMPLIMIENTO-SEMANAS-12-16](RDA3/CUMPLIMIENTO-SEMANAS-12-16.md) y la [guía de defensa del Reto 3](RDA3/GUIA-DEFENSA-RETO3.md).
5. Las etapas anteriores, si hace falta: [RDA2](RDA2/README.md) y [RDA1](RDA1/README.md).

## Cómo se conecta

- Cada desarrollo empieza con un plan (`planes/`). Las auditorías de cada etapa (`RDA2/auditorias/`, `RDA3/auditorias/`)
  revisan lo que salió de esos planes.
- El estado vigente y técnico del sistema está en [CLAUDE.md](../CLAUDE.md). Los documentos de cada etapa describen su fecha.
- `02-arquitectura/MODELO-DE-DATOS.md` se genera con `npm run docs:modelo` y no se edita a mano.
- No se versionan (están en `.gitignore`, el repositorio es público): `RDA3/Doc_RDA3_Implementar/` (libros del curso)
  y `lab-capturas/`.

## Más a fondo

- [Módulo Vuelos](../src/modules/vuelos/README.md) · [Contratos](../contracts/README.md) · [Despliegue](../deploy/README.md)

← Volver a [README principal](../README.md)
