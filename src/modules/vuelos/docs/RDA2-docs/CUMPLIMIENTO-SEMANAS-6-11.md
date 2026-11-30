# Cumplimiento del sistema frente a la guía RDA2 (semanas 6-11)

Contraste del sistema (Vuelos, RAM Alliance) con `RDA2_Guia_Semanas_6-11_Integracion_de_Sistemas.md`. Marca **[NUEVO]** lo agregado en la ronda de cierre de brechas (noviembre de 2026). Las rutas son relativas a la raíz del repositorio. El mapeo semana a semana anterior está en [MAPEO-GUIA-RDA2.md](MAPEO-GUIA-RDA2.md); este documento lo complementa con el estado actual y la evidencia.

## Resumen

| Semana | Estado | Dónde verlo |
|---|---|---|
| S6 · EDA, Saga, RabbitMQ | Cumple | [S6](#s6--eda-saga-rabbitmq), [CONTRATOS-DE-EVENTOS.md](CONTRATOS-DE-EVENTOS.md) |
| S7 · Contratos y compatibilidad | Cumple (con ejemplo MAJOR **[NUEVO]**) | [S7](#s7--esquemas-compatibilidad-y-contratos) |
| S8 · Gateway, BFF, Mesh | Cumple en local (Kong no se despliega) | [S8](#s8--gateway-bff-y-service-mesh) |
| S9 · Pruebas y contract testing | Cumple (Pact + Playwright + CI separada **[NUEVO]**) | [S9](#s9--pruebas-de-integración-y-contract-testing) |
| S10 · Observabilidad | Parcial: métricas y alerta DLQ **[NUEVO]**; trazas distribuidas solo planificadas | [S10](#s10--observabilidad) |
| S11 · Seguridad | Cumple (helmet, Swagger acotado, auditoría 401/403 **[NUEVO]**) | [S11](#s11--seguridad-en-integraciones) |

## S6 · EDA, Saga, RabbitMQ

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| Evento en pasado con envelope (`correlation_id`, timestamp, payload mínimo) | Cumple | `src/modules/vuelos/common/domain-event-bus.ts` |
| Saga con compensaciones inversas (LIFO) | Cumple | `src/modules/vuelos/esb/saga-orchestrator.ts`, `src/modules/vuelos/ecommerce/ordenes/compras.service.ts` |
| Orquestación para flujos regulados (pagos), coreografía para el resto | Cumple | `src/modules/vuelos/docs/RDA2-docs/MAPEO-GUIA-RDA2.md` |
| Consumidores idempotentes (at-least-once) | Cumple | `src/modules/vuelos/services/idempotency.service.ts`, `src/modules/vuelos/ecommerce/ordenes/reconciliacion.service.ts` |
| RabbitMQ con ACK, reintentos y DLQ | Cumple | `src/modules/vuelos/esb/rabbitmq.transport.ts` (3 reintentos, luego `q.dead_letter`) |
| Alerta «DLQ mayor que 10» | **[NUEVO]** Cumple | `src/modules/vuelos/esb/rabbitmq.transport.ts`: log `dlq.alerta` con umbral `DLQ_ALERT_THRESHOLD` (10) y gauge `vuelos_dlq_mensajes` |
| `correlation_id` en eventos, logs y respuestas | Cumple | `src/modules/vuelos/common/correlation.ts`, `src/modules/vuelos/common/winston-logger.ts` |
| Nueva funcionalidad = nuevo consumidor | Cumple | auditoría, notificaciones y webhooks se suscriben al bus sin tocar al productor |
| Timeouts en la saga de compra | Pendiente | decisión consciente: la saga es reanudable por estado, ver [Pendiente](#pendiente--decisiones-conscientes) |
| Kafka para analítica | No aplica | ver [Pendiente](#pendiente--decisiones-conscientes) |

## S7 · Esquemas, compatibilidad y contratos

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| JSON Schema por evento + AsyncAPI | Cumple | `contracts/eventos/`, `contracts/vuelos-eventos-asyncapi.yaml` |
| Validación con `ajv` en runtime | Cumple | `src/modules/vuelos/common/event-schemas.ts` (`EVENT_SCHEMA_MODE`) |
| Clasificar MAJOR/MINOR/PATCH y bloquear en CI | Cumple | `src/modules/vuelos/common/schema-compat.ts`, `scripts/check-schema-compat.ts`, `.github/workflows/ci.yml` |
| Ejemplo de cambio incompatible (v2 con campo requerido nuevo) | **[NUEVO]** Cumple | `contracts/eventos/hold.expired.v2.schema.json` (`seatsReleased` y `expiredAt` requeridos) |
| Versiones MAJOR conviven; se declara la publicada | **[NUEVO]** Cumple | `PUBLISHED_MAJOR` en `src/modules/vuelos/common/event-schemas.ts` |
| Casos MINOR (campo opcional) y MAJOR (requerido) demostrados | **[NUEVO]** Cumple | `src/modules/vuelos/common/schema-compat.spec.ts` |
| Protobuf: no reutilizar números de campo | **[NUEVO]** Cumple | `reserved 50 to 59` en `src/proto/inventory.proto` |
| Contrato como artefacto versionado y generado | Cumple | `contracts/vuelos-openapi-v2-ram-alliance.yaml` (generado), spec `contract-v2-build.spec.ts` |
| Compatibilidad transitiva (`BACKWARD_TRANSITIVE`) | Parcial | la política se compara contra la versión previa; ver [CONTRATOS-DE-EVENTOS.md](CONTRATOS-DE-EVENTOS.md) |

## S8 · Gateway, BFF y Service Mesh

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| Kong DB-less: JWT, rate-limit, tamaño, `correlation-id` | Cumple (solo local) | `deploy/gateway/kong.yml`, `deploy/gateway/README.md` |
| Demostración 200 y luego 429 | Cumple | `scripts/gateway-smoke.js` (`npm run gateway:smoke`) |
| BFF por cliente (móvil, web, admin) | Cumple | `src/modules/vuelos/ecommerce/bff/` |
| Aggregator | Cumple | `src/modules/vuelos/gateway/` (GraphQL con DataLoaders) |
| Sin lógica de negocio en el Gateway | Cumple | `kong.yml` solo tiene reglas de borde; propiedad y penalizaciones las valida la API |
| Service Mesh justificado | Decisión documentada | `src/modules/vuelos/docs/RDA2-docs/MAPEO-GUIA-RDA2.md` |
| `proxy-cache`, `key-auth` | No implementado | el rate-limit y el JWT cubren lo pedido; ver [Pendiente](#pendiente--decisiones-conscientes) |

## S9 · Pruebas de integración y contract testing

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| Pirámide: muchas unitarias, integración, pocos E2E | Cumple | `*.spec.ts` (unitarias), `src/modules/vuelos/testing/*.integration.spec.ts` (Postgres real + supertest) |
| Pact consumidor (consumer-driven) | **[NUEVO]** Cumple | `frontend/tests/pact/vuelos.pact.ts` genera `contracts/pact/vuelos-frontend-vuelos-api.json` |
| Verificación del proveedor contra la API real | **[NUEVO]** Cumple | `src/modules/vuelos/testing/pact-provider.integration.spec.ts` |
| E2E de flujos críticos (3 a 4) | **[NUEVO]** Cumple | `frontend/e2e/busqueda.e2e.ts`, `compra-invitado.e2e.ts`, `rutas-protegidas.e2e.ts`; config en `frontend/playwright.config.ts` |
| CI fail-fast: lint, unitarias con cobertura, integración, contrato | **[NUEVO]** Cumple | `.github/workflows/ci.yml`: unitarias sin base de datos con `--coverage` (artifact `backend-coverage`) → integración → Pact proveedor; frontend: pact + e2e |
| Informe de cobertura | **[NUEVO]** Cumple | artifact `backend-coverage` del job `backend`; `npm run test:cov` en local. Se interpreta como señal, no como meta |
| Contratos con matchers, no valores exactos | Cumple | `frontend/tests/pact/vuelos.pact.ts` |
| Pact Broker y `can-i-deploy` | Pendiente | el pacto vive en el repositorio (`contracts/pact/`), no en un Broker; con un solo consumidor no se justifica |
| Mutation testing (Stryker) | No aplica | auditoría periódica opcional |

## S10 · Observabilidad

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| Logs estructurados JSON con `correlation_id` | Cumple | `src/modules/vuelos/common/winston-logger.ts` |
| Métricas en formato Prometheus | **[NUEVO]** Cumple | `GET /api/v1/metrics`: `src/modules/vuelos/ecommerce/admin/metrics.controller.ts`, `src/modules/vuelos/common/prometheus-metrics.ts`; acceso con `METRICS_TOKEN` (comparación en tiempo constante, `common/metrics-auth.ts`) o JWT ADMIN; el resto, 401 |
| Alerta DLQ y gauge `vuelos_dlq_mensajes` | **[NUEVO]** Cumple | `src/modules/vuelos/esb/rabbitmq.transport.ts` |
| Trazabilidad de punta a punta (flujo y mapa) | Cumple | `/admin/trazabilidad` en `src/modules/vuelos/ecommerce/admin/trazabilidad.*`, `src/modules/vuelos/common/topologia.ts` |
| Auditoría de eventos y sagas | Cumple | `src/modules/vuelos/ecommerce/observabilidad/` |
| Trazas distribuidas (OpenTelemetry, Jaeger) | Solo planificado | `src/modules/vuelos/docs/planes/2026-11-18-opentelemetry-compra.md` |
| Dashboards Grafana, ELK | No implementado | el endpoint `/metrics` queda listo para Prometheus; sin servidor de scraping desplegado |

## S11 · Seguridad en integraciones

| Requisito de la guía | Estado | Evidencia (ruta) |
|---|---|---|
| JWT con algoritmo fijo, `iss` y `exp` | Cumple | `src/modules/vuelos/auth/token.service.ts` |
| OAuth2 `client_credentials` + scopes | Cumple | `src/modules/vuelos/v2/auth/` (`PartnerAuthGuard`, `@RequiresScope`) |
| RBAC con `JwtAuthGuard` antes de `RolesGuard` | Cumple | `src/modules/vuelos/auth/jwt-auth.guard.ts`, `src/modules/vuelos/auth/roles.guard.ts`, `@Roles('ADMIN')` en los controladores admin |
| ABAC por propiedad del recurso | Cumple | `ownerId` es el `sub` verificado; ver [matriz](#matriz-rbac) |
| Contraseñas con hash lento y bloqueo | Cumple | scrypt, bloqueo tras 5 intentos fallidos (`src/modules/vuelos/ecommerce/identidad/identidad.service.ts`) |
| Cabeceras de seguridad (helmet) | **[NUEVO]** Cumple | `src/modules/vuelos/common/seguridad-http.ts`, `src/main.ts` |
| Swagger `/api/docs` no público en producción | **[NUEVO]** Cumple | solo fuera de producción o con `SWAGGER_PUBLIC=true`; `/api/docs-v2` sigue público (lo usa Booking) |
| `X-User-Roles` no eleva privilegios en tokens de servicio | **[NUEVO]** Cumple | `src/modules/vuelos/v2/auth/partner-auth.guard.ts` ignora la cabecera y deja `roles = []` |
| Auditar 401/403 (intentos denegados) | **[NUEVO]** Cumple | `src/modules/vuelos/common/acceso-denegado.ts` (`acceso.denegado`, máximo 120 por minuto, sin secretos) llamado desde los tres guards |
| Auditoría de logins y cambios de roles | Cumple | `registrarAccion` (`common/traza-acciones.ts`), `auditoria_administrativa` |
| SSRF y HMAC en webhooks | Cumple | `src/modules/vuelos/common/safe-http.ts`, `src/modules/vuelos/services/webhooks.service.ts` |
| Datos personales cifrados | Cumple | `src/modules/vuelos/common/cifrado.ts` |
| Secretos fuera del código | Cumple | variables de entorno validadas al arrancar (`common/vuelos-config.ts`) |
| Refresh token, revocación, rotación de clave JWT | Pendiente | ver [Pendiente](#pendiente--decisiones-conscientes) |
| TLS en tráfico interno y mTLS | Parcial | TLS a la base de datos (`DB_SSL_CA`) y HTTPS en el borde de Azure; resto, ver [Pendiente](#pendiente--decisiones-conscientes) |

## OWASP API Security Top 10

| Categoría | Estado | Cómo se cubre |
|---|---|---|
| API1 Autorización a nivel de objeto | Cumple | `ownerId` = `sub` verificado; la orden ajena responde 404 (`ordenPropia`); v2 responde 404 a la reserva de otro usuario |
| API2 Autenticación rota | Cumple | JWT HS256 fijo, scrypt, bloqueo, límite de inicios de sesión; falta refresh/revocación (ver Pendiente) |
| API3 Propiedades a nivel de objeto | Cumple | DTO explícitos, `ValidationPipe` con whitelist, contacto enmascarado, secretos de webhook nunca devueltos |
| API4 Consumo sin límite | Cumple | `GLOBAL_RATE_LIMIT_MAX`, límites por login y por invitado, 1 MB en Kong, paginación acotada |
| API5 Autorización a nivel de función | Cumple | `@Roles('ADMIN')` y `@RequiresScope`; probado 401 anónimo y 403 invitado/cliente |
| API6 Flujos de negocio sensibles | Parcial | idempotencia en compra, límites por invitado, auditoría `acceso.denegado` **[NUEVO]**; sin detección de patrones anómalos |
| API7 SSRF | Cumple | `src/modules/vuelos/common/safe-http.ts` (IP pública, dirección fijada, sin redirecciones) |
| API8 Configuración incorrecta | **[NUEVO]** Cumple | helmet, Swagger acotado, `X-User-Roles` ignorado, configuración validada al arrancar, opciones inseguras prohibidas en producción |
| API9 Inventario inadecuado | Cumple | contratos generados y verificados en CI (`contracts/`), v1 y v2 documentadas |
| API10 Consumo inseguro de APIs | Parcial | respuestas de socios con tamaño y tiempo acotados y circuit breaker; el esquema de la respuesta se valida solo en los adaptadores implementados |

## Matriz RBAC

Roles del sistema: `CUSTOMER`, `GUEST` (identidad efímera `guest:<id>`), `ADMIN` (siempre incluye `CUSTOMER`) y `PARTNER` (token OAuth2 de servicio con scopes `flights:*`: `read`, `hold`, `book`, `cancel`, `ops`, `admin`, `webhooks`). Menor privilegio: el rol `ADMIN` se concede solo desde `PUT /admin/usuarios/:id/roles`.

| Recurso | CUSTOMER | GUEST | ADMIN | PARTNER (scopes) |
|---|---|---|---|---|
| Búsqueda y catálogo (`/disponibilidad`, `/localidades`) | Sí | Sí | Sí | Sí (`flights:read`, API v2) |
| Ofertas y compra (`/ofertas`, hold, checkout) | Sí | Sí | Sí | Sí (`flights:hold`, `flights:book`) |
| Órdenes propias (`/ordenes/:numero`) | Sí (dueño) | Sí (dueño) | Sí (dueño) | Solo sus reservas v2 (dueño `partner:<client>:user:<X-User-Id>`) |
| Órdenes ajenas | 404 | 404 | Solo por `/admin/*` (auditado) | 404 (v2) |
| Panel admin (`/admin/*`, BFF `/admin/ordenes/:n/expediente`) | 403 | 403 | Sí (`@Roles('ADMIN')`) | 401 (token de servicio sin rol) |
| `GET /api/v1/metrics` | 401 | 401 | Sí (JWT ADMIN) | 401, salvo que presente `METRICS_TOKEN` |
| API v2 (`/api/v2/vuelos/*`) | No (exige token de servicio) | No | No | Sí, solo con el scope de cada operación (`403` si falta) |

Notas verificadas en código: `RolesGuard` solo acompaña a `JwtAuthGuard`; `PartnerAuthGuard` ignora `X-User-Roles` y deja `roles = []`; el acceso de ADMIN a datos ajenos deja registro en `auditoria_administrativa`. Las pruebas de 401/403 están en `src/modules/vuelos/auth/guards-auditoria.spec.ts` y en las suites de integración.

## Test doubles usados (taxonomía de Meszaros)

| Doble | Tipo | Dónde | Por qué |
|---|---|---|---|
| Socio simulado | Fake | `src/modules/vuelos/testing/partner-falso.ts` | Un servicio funcional mínimo sustituye a Booking y a los socios: determinista, sin red |
| Pasarela de pago, antifraude y correo simulados | Fake (puertos) | `src/modules/vuelos/ecommerce/pagos/ports/simulated-adapters.ts` | La fase no integra Payment real; el puerto permite sustituirlo sin tocar la saga y fallar a voluntad |
| `jest.fn()` / `jest.spyOn()` en unitarias | Stub y spy | `*.spec.ts` | Stub para valores fijos; spy cuando hay que verificar cuántas veces y con qué argumentos se llama (publicar un evento, anular una autorización) |
| `page.route('**/api/v1/**')` de Playwright | Stub de red | `frontend/e2e/support/api.ts` | El E2E corre en CI sin backend; el navegador es real y la API responde con datos fijos |
| Mock server de Pact | Mock (estricto) | `frontend/tests/pact/vuelos.pact.ts` | Falla la prueba si el consumidor no hace la llamada declarada; produce el pacto que el proveedor verifica |
| Postgres real de pruebas | Sin doble (a propósito) | `src/modules/vuelos/testing/*.integration.spec.ts` | Los mocks no prueban concurrencia ni inventario: se usa la base real en un esquema aislado |

## Pendiente / decisiones conscientes

- **OpenTelemetry y Jaeger:** solo planificados en `src/modules/vuelos/docs/planes/2026-11-18-opentelemetry-compra.md`; hoy la trazabilidad es propia (`correlationId` y `/admin/trazabilidad`).
- **mTLS, TLS de RabbitMQ y Kong:** Kong y RabbitMQ solo existen en la demo local; en producción (Azure Container Apps, una réplica) el TLS lo termina el borde de la plataforma y la base de datos usa TLS con CA propia.
- **Service mesh:** no aplica con una réplica y pocos servicios (la guía lo desaconseja de 2 a 5 microservicios); la decisión está en `MAPEO-GUIA-RDA2.md`.
- **Refresh token, revocación y rotación de `JWT_SECRET`:** el access token es de vida corta; no hay refresh ni lista de revocación, y cambiar `JWT_SECRET` invalida todos los tokens y los códigos QR emitidos.
- **Kafka y Avro:** no aplican; RabbitMQ cubre el flujo transaccional y los contratos de eventos son JSON Schema. No hay analítica en streaming.
- **Pact Broker y `can-i-deploy`:** el pacto se versiona en Git; un Broker se justifica con varios consumidores.
- **Timeouts en la saga de compra y `proxy-cache`/`key-auth` en Kong:** no implementados; la saga se reanuda por estado y el Gateway no se despliega.

## Cómo comprobarlo

```bash
npm run test:unit                 # unitarias, sin base de datos
npm run test:cov                  # con informe de cobertura (carpeta coverage/)
npm run test:integration          # requiere TEST_DATABASE_URL y Docker Desktop
npm run test:pact:provider        # verifica el pacto contra la API real
npm run contract:events:check     # compatibilidad de los esquemas de eventos
cd frontend && npm run test:pact && npm run test:e2e   # Pact consumidor y Playwright

curl -I http://localhost:3000/api/v1/health/live       # cabeceras de helmet (X-Content-Type-Options, etc.)
curl -i http://localhost:3000/api/docs                 # 404 con NODE_ENV=production
curl -i http://localhost:3000/api/v1/metrics           # 401 anónimo
curl -H "Authorization: Bearer <JWT ADMIN o METRICS_TOKEN>" http://localhost:3000/api/v1/metrics
```

Para ver las denegaciones auditadas, provocar un 401 o 403 y consultar `GET /admin/trazabilidad?tipo=acceso.denegado` con un token ADMIN.
