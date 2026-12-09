# RAM Alliance · Sistema de venta de vuelos

Sistema de venta de vuelos del proyecto de Integración de Sistemas (etapa vigente: **RDA3**, semanas 12-16): **núcleo GDS** (búsqueda, holds, reservas, billetes, posventa, check-in, webhooks) + **e-commerce** (identidad, ofertas, pagos simulados, órdenes) + **API v2 para Booking** + **panel admin** + **trazabilidad**. Backend NestJS 10 + TypeORM + PostgreSQL; frontend React (en producción) y app Flutter (web, Android y Windows; paridad 31/31 con React, pendiente del cambio). Rama de trabajo: `vuelos`.

## Arquitectura

```mermaid
flowchart LR
  U[Navegador] --> N[Frontend React<br/>Netlify]
  N -->|/api/v1 y /graphql| A
  F[App Flutter<br/>web · Android · Windows] -.->|/api/v1| A
  B[Booking socio] -->|/api/v2| A
  A[API NestJS<br/>Azure Container Apps] --> D[(Postgres<br/>Azure PostgreSQL<br/>brazilsouth)]
  A -->|webhooks CloudEvents + stock| B
  A -.->|solo demo local| R{{RabbitMQ}}
  R -.-> S[Satélites: auditoría,<br/>notificaciones, webhooks]
  K[Kong] -.->|solo local| A
```

Línea continua = producción. Línea punteada = solo local / demo de microservicios.

## Componentes

| Componente | Carpeta | README |
|---|---|---|
| Módulo Vuelos (núcleo GDS, v2, gateway GraphQL, ESB) | `src/modules/vuelos/` | [README](src/modules/vuelos/README.md) |
| E-commerce (órdenes, pagos, admin, BFF, trazabilidad) | `src/modules/vuelos/ecommerce/` | [README](src/modules/vuelos/ecommerce/README.md) |
| Código raíz del backend y satélites | `src/` | [README](src/README.md) |
| Frontend React (el que está en producción) | `frontend/` | [README](frontend/README.md) |
| App Flutter (sustituye a React; plan y runbook en [MIGRACION-FLUTTER](docs/RDA3/MIGRACION-FLUTTER.md)) | `app_flutter/` | [README](app_flutter/README.md) |
| Contratos (OpenAPI, eventos, socios) | `contracts/` | [README](contracts/README.md) |
| Despliegue (Azure, Kong) | `deploy/` | [README](deploy/README.md) |
| Imágenes de la demo de microservicios | `docker/` | [README](docker/README.md) |
| Scripts de contratos, modelo y smoke | `scripts/` | [README](scripts/README.md) |
| Volcado SQL de referencia | `database/` | [README](database/README.md) |
| CI y publicación de imagen | `.github/workflows/` | [README](.github/workflows/README.md) |
| Documentación (planes, auditorías, guías) | `docs/` | [README](docs/README.md) |

## Entornos reales

| Pieza | Dónde |
|---|---|
| API | **Azure Container Apps**, `westus`, 1 réplica máx., `minReplicas 0` (duerme sin tráfico) |
| Imagen | GHCR, construida por `container.yml`, etiquetada con el sha; se despliega con `deploy/azure/desplegar.sh` |
| Base de datos | **Azure Database for PostgreSQL Flexible Server** `vuelos-pg-a02cde`, `brazilsouth`, B1ms, PG 16 (TLS con certificado público, sin `DB_SSL_CA`); ver [deploy/azure](deploy/azure/README.md) |
| Frontend | Netlify (React). La app Flutter aún no está publicada: web en un segundo sitio Netlify, APK y zip de Windows como artefactos de `flutter-release.yml` |
| Railway / Neon / Aiven | **Ya no se usan** (Aiven: terminó la prueba) |
| Kong, RabbitMQ, satélites | Solo local / demo |

## Puesta en marcha local

```bash
npm install
docker compose up -d        # Postgres 16; puerto 5432 en docker-compose.yml
npm run start:dev           # API en :3000 (synchronize crea el esquema)
npm run seed:vuelos         # vuelos, tarifas, mercado, aeropuertos (ADMIN_EMAIL + ADMIN_PASSWORD crean un admin)
cd frontend && npm install && npm run dev    # Vite en :5173
cd app_flutter && flutter pub get && flutter run -d chrome --web-port 5180   # o -d windows / un emulador Android
```

- Necesitas `.env` con `JWT_SECRET` (≥ 32 caracteres) y `DATABASE_URL`; ver `.env.example`.
- Si el 5432 está ocupado, hay un `docker-compose.override.yml` local que publica Postgres en **5433**; entonces `DATABASE_URL` debe usar 5433.
- Swagger: `http://localhost:3000/api/docs` (v2: `/api/docs-v2`).
- Gateway Kong local: `docker compose --profile gateway up -d kong` → `:8000` (ver [deploy/gateway](deploy/gateway/README.md)).
- Trazas (RDA3): `docker compose --profile observabilidad up -d` levanta Jaeger (UI `:16686`, OTLP `:4318`); la API traza solo con `OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318`.
- Caos local (RDA3, nunca en producción: la config lo rechaza): `CHAOS_ENABLED=true`, `CHAOS_FAIL_RATE`, `CHAOS_TARGETS=booking-stock,estado-vuelo`.

**Demo de microservicios** (núcleo + 3 satélites + RabbitMQ + Kong + frontend; Kong en `:8000`, frontend en `:8080`):

```bash
npm run micro:build && npm run micro:up && npm run micro:smoke
npm run micro:down          # -- -v borra también el volumen
```

Necesita `docker/.env.microservicios` (parte de `docker/.env.microservicios.example`).

## Calidad

| Comando | Qué comprueba |
|---|---|
| `npm run lint` | ESLint, debe quedar en 0 errores |
| `npm test` | Unitarios; con `TEST_DATABASE_URL` también integración |
| `npm run build` | Compila (specs incluidos) |
| `npm run contract:events:check` | Esquemas de eventos compatibles hacia atrás |
| `npm run contract:v2:build` | Regenera nuestro contrato v2 |
| `npm run contract:export` | Regenera el OpenAPI de todo el sistema (`OPENAPI_URL`) |
| `npm run comparar:esb` | Latencia ESB (GraphQL `vuelos.estado`) vs REST directo contra una API en marcha (RDA3) |
| `npm run etl:catalogo [-- --cdc]` | Pipeline ETL del catálogo (API + CSV legado) → `etl-out/`; `--cdc` sigue el feed del outbox (RDA3) |
| `cd app_flutter && flutter analyze && flutter test` | App Flutter: unitarios, widgets, accesibilidad y contrato |

## Contratos

| Contrato | Archivo |
|---|---|
| v1 GDS (escrito a mano) | `contracts/vuelos-openapi.yaml` |
| v2 plantilla de Booking (no se edita) | `contracts/vuelos-openapi-v2.yaml` |
| v2 propio (generado) | `contracts/vuelos-openapi-v2-ram-alliance.yaml` |
| E-commerce (generado) | `contracts/vuelos-ecommerce-openapi.yaml` |
| Eventos | `contracts/eventos/` + `contracts/vuelos-eventos-asyncapi.yaml` |
| Socios (Alojamientos, Autos, Atracciones) | `contracts/socios/` |

Detalle en [contracts/README.md](contracts/README.md).

## Mapa de navegación

Toda la documentación está en [docs/](docs/README.md): requisitos, arquitectura, guías, equipo, una carpeta por etapa (RDA1, RDA2, RDA3) y los planes.

### RDA3 · semanas 12-16 (etapa vigente)

Índice de la etapa: [docs/RDA3](docs/RDA3/README.md) · cumplimiento: [CUMPLIMIENTO-SEMANAS-12-16.md](docs/RDA3/CUMPLIMIENTO-SEMANAS-12-16.md) · defensa: [GUIA-DEFENSA-RETO3.md](docs/RDA3/GUIA-DEFENSA-RETO3.md).

| Semana · tema | Código | Evidencia |
|---|---|---|
| S12 · interoperabilidad (JSON-LD, HAL) | [ecommerce/catalogo](src/modules/vuelos/ecommerce/catalogo/README.md), [ecommerce/bff](src/modules/vuelos/ecommerce/bff/README.md), `ecommerce/interop/` | [INTEROPERABILIDAD.md](docs/RDA3/INTEROPERABILIDAD.md) |
| S13 · ESB vs directo, agregador | [vuelos/gateway](src/modules/vuelos/gateway/README.md), [vuelos/esb](src/modules/vuelos/esb/README.md), [scripts](scripts/README.md) | [ESB-VS-DIRECTO.md](docs/RDA3/ESB-VS-DIRECTO.md) |
| S14 · integración de datos (ETL, calidad, CDC) | `src/modules/vuelos/etl/`, [scripts](scripts/README.md) | [INTEGRACION-DE-DATOS.md](docs/RDA3/INTEGRACION-DE-DATOS.md) |
| S15 · resiliencia (retry, breaker, bulkhead, fallback, DLQ, caos) | [vuelos/common](src/modules/vuelos/common/README.md), [vuelos/v2](src/modules/vuelos/v2/README.md), [vuelos/services](src/modules/vuelos/services/README.md) | [GAME-DAY.md](docs/RDA3/GAME-DAY.md), [PRUEBAS-TRANSACCIONALES.md](docs/RDA3/PRUEBAS-TRANSACCIONALES.md) |
| S16 · arquitectura híbrida, traza única, clientes, auditoría de rutas | `src/tracing.ts`, [vuelos/testing](src/modules/vuelos/testing/README.md), [app_flutter](app_flutter/README.md), [frontend](frontend/README.md) | [CUMPLIMIENTO-SEMANAS-12-16.md](docs/RDA3/CUMPLIMIENTO-SEMANAS-12-16.md) |

**Auditoría del sistema completo (C15)** → [completa](docs/RDA3/auditorias/AUDITORIA-2026-12-08-sistema-completo.md) · [corta](docs/RDA3/auditorias/C15-AUDITORIA-2026-12-08-sistema-completo.md). **App Flutter** → [MIGRACION-FLUTTER.md](docs/RDA3/MIGRACION-FLUTTER.md).

### RDA2 · semanas 6-11

**(a) Cuaderno semanas 7-11** (cuaderno: [RETO-2-CORTO.md](docs/RDA2/auditorias/RETO-2-CUADERNO/RETO-2-CORTO.md))

| Semana · tema | Carpetas y README |
|---|---|
| S7 · contratos | [contracts/](contracts/README.md), [vuelos/common](src/modules/vuelos/common/README.md) |
| S8 · gateway | [deploy/gateway](deploy/gateway/README.md), [vuelos/gateway](src/modules/vuelos/gateway/README.md), [ecommerce/bff](src/modules/vuelos/ecommerce/bff/README.md) |
| S9 · pruebas | [vuelos/testing](src/modules/vuelos/testing/README.md), [.github/workflows](.github/workflows/README.md) |
| S10 · observabilidad | [ecommerce/observabilidad](src/modules/vuelos/ecommerce/observabilidad/README.md), [vuelos/common](src/modules/vuelos/common/README.md) |
| S11 · seguridad | [vuelos/auth](src/modules/vuelos/auth/README.md), [vuelos/v2](src/modules/vuelos/v2/README.md), [vuelos/common](src/modules/vuelos/common/README.md) |

**Cumplimiento S6-S11** → [CUMPLIMIENTO-SEMANAS-6-11.md](docs/RDA2/CUMPLIMIENTO-SEMANAS-6-11.md) (evidencia por requisito, OWASP, matriz RBAC).

**(b) Auditorías C01-C14** → todas en [auditorias/README.md](docs/RDA2/auditorias/README.md).

### RDA1

Auditorías históricas en [docs/RDA1](docs/RDA1/README.md).

## Más documentación

- [CLAUDE.md](CLAUDE.md): descripción técnica vigente del sistema.
- [HEURISTICAS-NIELSEN.md](docs/RDA2/HEURISTICAS-NIELSEN.md)
- [CONTENEDORES-POR-MICROSERVICIO.md](docs/RDA2/CONTENEDORES-POR-MICROSERVICIO.md)
- [Planes de implementación](docs/planes/README.md)
- [Arquitectura y modelo de datos](docs/02-arquitectura/README.md) · [Requisitos](docs/01-requisitos/README.md)
