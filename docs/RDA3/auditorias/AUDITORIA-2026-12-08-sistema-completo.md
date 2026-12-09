# Auditoría — Sistema completo (backend, frontends, datos, integración y despliegue) — 2026-12-08

- **Plan:** auditoría transversal, sin un plan único. Cubre lo construido en todos los planes de [`docs/planes/`](../../planes/README.md); el comportamiento esperado se toma de [`CLAUDE.md`](../../../CLAUDE.md).
- **Fecha del plan:** no aplica (última auditoría por plan: [C14, 2026-11-13](../../RDA2/auditorias/C14-AUDITORIA-2026-11-13-microservicios-y-rediseno-frontend.md)).
- **Commits auditados:** de `35b0b5c` (rediseño del frontend, base de C14) a `f26f28d` (2026-12-07, «RDA3 weeks 12-16: interoperability, ESB comparison, ETL, resilience, tracing», 90 archivos, +5496/−217). Rango completo: 20 commits, 564 archivos, +91 949/−346 (incluye la app Flutter F0-F6, seguridad y métricas de RDA2, cambio de base a Azure PostgreSQL).
- **Alcance:** backend NestJS (`src/`: v1, v2 Booking, e-commerce, ESB, GraphQL, BFF, trazabilidad, métricas, RDA3 interoperabilidad/ETL/resiliencia/tracing), frontend React (`frontend/`, en producción), app Flutter (`app_flutter/`), contratos (`contracts/`), migraciones, CI/CD (`.github/workflows/`), Docker/Kong (demo local) y despliegue real (Azure Container Apps `vuelos-api` westus, Azure PostgreSQL `vuelos-pg-a02cde` brazilsouth, Netlify `ram-alliance.netlify.app`).
- **Método:** tres exploraciones en paralelo (backend y seguridad; datos, integración y despliegue; frontends), relectura de los hallazgos altos y de varios medios, ejecución de la batería de pruebas y de `npm audit`, y sondeos HTTP de solo lectura a producción. Marcas en cada hallazgo:
  - **[V]** releído en el código por quien audita.
  - **[E]** procede de una exploración y no se releyó.
  - **[observado]** visto al ejecutar o usar el sistema.
  - **[confirmado en producción]** comprobado contra el despliegue real.
- **No cubierto:** pruebas de penetración activas, pruebas de carga, accesibilidad con lector de pantalla, configuración de Netlify (variables), protección de ramas de GitHub, `migration:check:vuelos` contra la base de producción, historial de git en busca de secretos (`git log -p`), lectura completa de `testing/*.integration.spec.ts`.

## 1. Resumen ejecutivo

1. **Bien construido:** la base es sólida y está probada. Pasan lint, build, 72 suites / 658 pruebas del backend (con Postgres real), 65 archivos / 412 pruebas del frontend, `flutter analyze` sin problemas y 585 pruebas de Flutter **[observado]**. En producción responden la salud de API y base, helmet, `/api/docs` oculto, `/metrics` protegido, CORS cerrado a orígenes ajenos y la introspección GraphQL desactivada **[confirmado en producción]**. La saga de compra, la idempotencia, el inventario sin sobreventa, el cifrado AES-GCM con índice ciego, el SSRF guard y el RBAC del panel admin no presentan fallos.
2. **Hallazgo principal:** un token de socio (OAuth2 `client_credentials`) atraviesa las rutas v1 porque `JwtAuthGuard` no mira `kind` ni `scopes` (A-1, **[V]**). Le siguen 27 vulnerabilidades conocidas en dependencias de producción del backend (1 crítica, 14 altas) y 4 del frontend (A-2, **[observado]**), y un sitio web sin CSP que guarda el token en `sessionStorage` (A-3, **[confirmado en producción]**).
3. **Temas del resto:** endurecimiento de autenticación (enumeración, bloqueo, revocación), firmas sin frescura, despliegue (imagen publicada sin esperar a CI, base abierta a todo Azure, sin plan de recuperación), CI/CD (acciones sin fijar, permisos), release de Flutter y detalles de zona horaria.

| Severidad | Cantidad |
|---|---|
| Crítica | 0 |
| Alta | 3 |
| Media | 15 |
| Baja | 11 |

## 2. Hallazgos críticos, altos, medios y bajos

### 2.1 Críticos

| ID | Hallazgo | Estado |
|---|---|---|
| — | Sin hallazgos críticos. | — |

### 2.2 Altos

| ID | Hallazgo | Impacto | Estado |
|---|---|---|---|
| A-1 | Token de socio aceptado en rutas v1 sin comprobar `kind` ni scopes **[V]** | Un socio con solo `flights:read` puede crear holds y reservas por `/api/v1` | abierto |
| A-2 | Dependencias de producción con vulnerabilidades conocidas: backend 1 crítica, 14 altas, 12 moderadas; frontend 2 altas, 2 moderadas **[observado]** | DoS (body-parser, multer, qs), XS-Search en Apollo, prototype pollution, open redirect en react-router | abierto |
| A-3 | Sitio web sin CSP ni cabeceras anti-framing/nosniff; el JWT y el último pedido viven en `sessionStorage` **[confirmado en producción]** | Un XSS (propio o de una dependencia) roba la sesión; clickjacking posible | abierto |

### 2.3 Medios

| ID | Hallazgo | Estado |
|---|---|---|
| M-1 | La imagen del backend se publica en GHCR (`:sha` y `:latest`) sin esperar a CI; `crear.sh` despliega `:latest` por defecto **[V]** | abierto |
| M-2 | PostgreSQL de producción acepta conexiones de cualquier recurso de Azure (regla «Allow Azure services» 0.0.0.0) **[confirmado en producción]** | abierto |
| M-3 | Sin plan de recuperación: backups de 7 días, sin geo-redundancia ni HA, restauración nunca probada **[confirmado en producción]** | abierto |
| M-4 | Webhook entrante de Booking sin control de frescura ni anti-replay (`X-Webhook-Timestamp` opcional y no validado) **[E]** | abierto |
| M-5 | Suscripciones de socios buscadas con `LIKE 'partner:<id>:%'`: el `_` permitido en el `clientId` actúa de comodín **[V]** | abierto |
| M-6 | Login responde 423 `ACCOUNT_LOCKED` antes de verificar la contraseña: revela que la cuenta existe y permite bloquear cuentas ajenas desde varias IP **[E]** | abierto |
| M-7 | Registro responde 409 `EMAIL_ALREADY_REGISTERED` sin límite propio: enumeración de correos **[E]** | abierto |
| M-8 | Desactivar un socio (kill-switch) no invalida sus tokens ya emitidos (válidos hasta 1 h) **[E]** | abierto |
| M-9 | La verificación pública de billetes devuelve el PNR; con una sola palabra del apellido se recupera la orden completa **[E]** | abierto |
| M-10 | Saga de compra: un pago `EN_PAGO` y un claim de idempotencia se reabren a los 120 s, y el comentario dice que la finalización es transaccional cuando en `executeSaga` no lo es **[V]** | abierto |
| M-11 | RabbitMQ: si falla la republicación para reintentar, el mensaje se devuelve a la cola sin límite (bucle) **[E]** | abierto |
| M-12 | `start:container` migra y siembra en cada arranque sin lock; un fallo del seed en segundo plano no se ve **[E]** | abierto |
| M-13 | CI/CD: acciones de GitHub con tags móviles (sin SHA) y `ci.yml` sin bloque `permissions:` **[E]** | abierto |
| M-14 | Release de Flutter: sin `FLUTTER_API_URL` los binarios salen apuntando a `localhost`, y sin secretos el APK se firma con la clave debug; ambos se publican igual **[E]** | abierto |
| M-15 | React: si falta `VITE_API_URL` el build apunta al host antiguo de Render, y los números de tarjeta de prueba deciden el resultado simulado aunque `VITE_SHOW_TEST_CARDS` esté apagado **[E]** | abierto |

### 2.4 Bajos

| ID | Hallazgo | Estado |
|---|---|---|
| B-1 | Compose de demo con credenciales por defecto y puertos publicados en todas las interfaces (5432, 5434, 5673, 15673) **[E]** | abierto |
| B-2 | `crear.sh` escribe secretos en claro en `.app.generada.json` y solo lo borra si termina bien **[E]** | abierto |
| B-3 | La cotización de cancelación creada desde el mostrador queda con el `ownerId` del admin **[E]** | abierto |
| B-4 | Ofertas ajenas responden 403 (no 404): oráculo de existencia sobre UUID **[E]** | abierto |
| B-5 | `/metrics` exento del rate limit global **[E]** | aceptado (token ≥ 24 caracteres) |
| B-6 | La documentación del detalle web HAL dice «sin datos personales» y expande pasajeros y contacto (solo para el dueño) **[E]** | abierto |
| B-7 | Un admin degradado conserva el rol hasta que caduca su JWT (1 h) **[E]** | aceptado (documentado en CLAUDE.md) |
| B-8 | Nombres de CSV y validaciones de fecha usan UTC o la zona del navegador en vez del día de Ecuador (React y Flutter) **[E]** | abierto |
| B-9 | Android sin `android:allowBackup="false"` ni reglas de extracción **[E]** | abierto |
| B-10 | El test de contrato de Flutter acepta rutas parecidas (`{}` comodín) y no registra llamadas con ruta en variable **[E]** | abierto |
| B-11 | La documentación dice `minReplicas` 0 y producción corre con 1; la API (westus) está a 150-170 ms de la base (brazilsouth) **[confirmado en producción]** | abierto (latencia aceptada) |

### 2.5 Revisado y sin hallazgo

- **Pruebas** **[observado]**: `npm run lint` 0 errores; `npm run build` OK; `npm run contract:events:check` compatible con HEAD; `npx jest` 72 suites / 658 pruebas (integración con Postgres real); frontend lint, 412 pruebas y build; `flutter analyze` sin problemas; `flutter test` 585 pruebas.
- **Producción** **[confirmado en producción]**: `/api/v1/health/live` y `/api/v1/health` 200; `/api/docs` 404; `/api/docs-v2` 200; `/api/v1/metrics` 401 sin token; `/api/v2/vuelos/health` 200; HSTS, `nosniff`, `X-Frame-Options`, `Referrer-Policy` en la API; un origen ajeno no recibe `Access-Control-Allow-Origin`; introspección GraphQL desactivada; base con `require_secure_transport=on`.
- **JWT y OAuth2** **[E]**: HS256 fijo con `iss`/`exp` (`auth/token.service.ts:37,45-48`), `JWT_SECRET` ≥ 32 y placeholder rechazado (`common/vuelos-config.ts:211-215`), scrypt y cliente señuelo en OAuth2 (`v2/auth/partner-auth.service.ts:31,51`), `X-User-Roles` ignorado (`v2/auth/partner-auth.guard.ts:65-66`).
- **RBAC y propiedad** **[E]**: todos los controladores admin con `JwtAuthGuard` + `RolesGuard` + `@Roles('ADMIN')`; propiedad en `booking-context.service.ts:45-47`, `ordenes.service.ts:252`, `identidad.service.ts:258`; GraphQL exige sesión y filtra suscripciones por dueño (`gateway/gateway.service.ts:106-115`, `gateway.resolver.ts:120`).
- **Saga, idempotencia e inventario** **[E]**: bloqueo de la oferta antes de cobrar, revalidación de precio y asientos, reanudación por estado (`ecommerce/ordenes/compras.service.ts:108-168`); índice único de orden activa por oferta (`ordenes/entities/orden.entity.ts:61`); clave de idempotencia por (key, ruta, dueño) con hash del cuerpo.
- **Cifrado** **[E]**: AES-256-GCM con IV aleatorio (`common/cifrado.ts:23-36`), HKDF para el índice ciego, `timingSafeEqual` en QR, métricas, contraseñas y HMAC de Booking.
- **SSRF y webhooks salientes** **[E]**: solo https e IP pública fijada, sin redirecciones, respuesta acotada (`common/safe-http.ts:26-84`); secretos cifrados y nunca devueltos.
- **Configuración** **[E]**: `WEBHOOKS_ALLOW_PRIVATE_HOSTS`, `PROVEEDORES_ALLOW_PRIVATE_HOSTS` y `CHAOS_ENABLED` rechazados en producción; `DATA_ENCRYPTION_KEY` obligatoria; errores 500 sin stack al cliente.
- **RDA3** **[E]**: JSON-LD/HAL solo por negociación de `Accept` sobre rutas ya protegidas; ETL sin rutas HTTP; caos solo ADMIN y apagado por defecto.
- **Datos y despliegue** **[E]**: cada entidad tiene su `CREATE TABLE` en una migración; ninguna columna con `default` de array; ningún secreto real versionado; Dockerfile multietapa con `USER node`; secretos de Azure como `secretRef`; sonda en `/health/live`; `maxReplicas` 1.
- **Frontends** **[E]**: sin `dangerouslySetInnerHTML` ni `console.log`; el número de tarjeta nunca sale del navegador; 401 cierra sesión; guards de rutas en ambos; `safeNext` impide redirecciones abiertas en Flutter; tráfico en claro de Android solo en debug; keystore fuera del repo; paridad de los commits recientes (solo ida y refresco del mapa de asientos) presente en ambos.

## 3. Evidencia concreta (archivo y elemento afectado)

| ID | Archivo | Elemento afectado | Evidencia |
|---|---|---|---|
| A-1 | `src/modules/vuelos/auth/jwt-auth.guard.ts` | `JwtAuthGuard.canActivate` | `:33` `request.auth = this.tokens.verify(...)` sin mirar `kind`/`scopes`; el único chequeo de `kind === 'service'` está en `v2/auth/partner-auth.guard.ts:53`. `vuelos.controller.ts:121` protege `POST /offers/hold` solo con `JwtAuthGuard`. El token de `partner-auth.service.ts:62` (`kind:'service'`) pasa. |
| A-2 | `package.json`, `frontend/package.json` | dependencias de producción | `npm audit --omit=dev`: backend `{critical:1, high:14, moderate:12}` (cross-spawn crítica; @apollo/server XS-Search, body-parser DoS, multer DoS, ws, lodash, js-yaml, @graphql-tools/utils altas); frontend `{high:2, moderate:2}` (react-router open redirect, zod agotamiento de memoria). |
| A-3 | `frontend/src/lib/storage.ts`, `app_flutter/lib/core/auth/token_store_web.dart` | token de sesión y último pedido; cabeceras de Netlify | `storage.ts:18,30` (`sessionStorage` del token), `:46` (pedido completo); `token_store_web.dart:13,26`. No existe `_headers` en `frontend/public` ni en `app_flutter/web`. `curl -I https://ram-alliance.netlify.app/` solo devuelve HSTS: sin CSP, `X-Frame-Options` ni `X-Content-Type-Options`. |
| M-1 | `.github/workflows/container.yml`, `deploy/azure/crear.sh` | job `image`, variable `IMAGE` | `container.yml:5-7` dispara en cada push a `vuelos`, sin `needs` ni `workflow_run`; `:31-33` publica `:${{ github.sha }}` y `:latest`. `crear.sh:16` `IMAGE=...:latest` por defecto. |
| M-2 | Azure PostgreSQL `vuelos-pg-a02cde`; `deploy/azure/README.md` | reglas de firewall | Única regla `AllowAllAzureServicesAndResourcesWithinAzureIps` 0.0.0.0; acceso público `Enabled`. |
| M-3 | Azure PostgreSQL `vuelos-pg-a02cde` | backup y HA | `backupRetentionDays=7`, `geoRedundantBackup=Disabled`, `highAvailability=Disabled`; ningún runbook de restauración en `deploy/azure/`. |
| M-4 | `src/modules/vuelos/v2/booking-inbound-v2.controller.ts` | `POST /api/v2/vuelos/webhooks/booking` | `:34-35,41` el HMAC cubre el cuerpo; `X-Webhook-Timestamp` es opcional y nunca se compara con la hora actual. |
| M-5 | `src/modules/vuelos/services/webhooks.service.ts` | `ownedBy()` | `:120` `Like(\`${account}:%\`)` sin escapar; `v2/auth/partner-auth.service.ts:69` permite `_` en el `clientId`. |
| M-6 | `src/modules/vuelos/ecommerce/identidad/identidad.service.ts` | `login()` | `:176-177` responde 423 si `bloqueadoHasta` es futuro antes de `verifyPassword` (`:180`); `:281` bloquea tras 5 fallos; el límite es solo por IP (`:31`). |
| M-7 | `src/modules/vuelos/ecommerce/identidad/identidad.service.ts` | `registrar()` | `:80` `EMAIL_ALREADY_REGISTERED` (409); solo el límite global de 300/min. |
| M-8 | `src/modules/vuelos/v2/auth/partner-auth.service.ts` | emisión de token | `:52` comprueba `activo` solo al emitir; `PartnerAuthGuard` no lo vuelve a mirar; TTL `JWT_TTL_SECONDS` 3600 (`common/vuelos-config.ts:144`). |
| M-9 | `src/modules/vuelos/ecommerce/ordenes/ordenes.service.ts` | `verificarBillete()`, `buscarPorCodigoYApellido()` | `:159` devuelve `pnr`; el QR lleva el PNR (`common/ticket-qr.ts`); `:285` acepta cualquier palabra del apellido de 2+ caracteres. |
| M-10 | `ecommerce/ofertas/ofertas.service.ts`, `services/idempotency.service.ts` | `STALE_PAYMENT_MS`, `STALE_CLAIM_MS`, `executeSaga` | `ofertas.service.ts:56,567` y `idempotency.service.ts:34,173-175` reabren a los 120 s; `idempotency.service.ts:31-33` afirma finalización transaccional, pero `:128-132` escribe COMPLETED fuera. El índice `UQ_ecom_ordenes_oferta_activa` evita la doble emisión. |
| M-11 | `src/modules/vuelos/esb/rabbitmq.transport.ts` | manejo de reintentos | `:231-234` si `publicar` falla, `canal.nack(mensaje, false, true)` reencola sin contador ni espera. |
| M-12 | `package.json`, `deploy/azure/generar-app.js` | script `start:container`, sonda | `package.json:31` `migration:run && (node seed.js &) && node dist/main`; `generar-app.js:74` revisión única; la sonda (`:67,86-88`) no refleja el seed. |
| M-13 | `.github/workflows/ci.yml`, `container.yml`, `flutter-release.yml` | `uses:` y `permissions` | `actions/checkout@v4`, `docker/build-push-action@v6`, `softprops/action-gh-release@v2`, etc. sin SHA; `ci.yml` sin `permissions:` (sí en `container.yml:10-12`). |
| M-14 | `app_flutter/lib/core/config/app_config.dart`, `android/app/build.gradle.kts`, `.github/workflows/flutter-release.yml` | `defaultApiUrl`, firma release, job `release` | `app_config.dart:18,25` `http://localhost:3000/api/v1` por defecto; `flutter-release.yml:66,90,114` `${API_URL:+--dart-define=...}`; `build.gradle.kts:55-60` firma con `debug` sin `key.properties`; `flutter-release.yml:62` solo avisa y `:122-139` publica. |
| M-15 | `frontend/src/api/client.ts`, `frontend/src/lib/cards.ts` | `API_BASE_URL`, `resolveGatewayChoice` | `client.ts:17` cae en `https://proyect-flights-rda1-plantilla.onrender.com/api/v1`; `cards.ts:185-188` usa `TEST_NUMBERS` sin mirar `showTestCards()` (igual en Flutter `cards.dart:333-340`). |
| B-1 | `docker-compose.yml`, `docker-compose.microservicios.yml` | `ports`, variables por defecto | `docker-compose.yml:6-11` `postgres/postgres` en 5432; `microservicios.yml:13,24,26,40,42-43,68` contraseñas `demo-*` y puertos 5434/5673/15673 en `0.0.0.0`. |
| B-2 | `deploy/azure/generar-app.js`, `deploy/azure/crear.sh` | `.app.generada.json` | `generar-app.js:60` escribe los secretos; `crear.sh:41` lo borra al final (ignorado por git, `.gitignore:58`). |
| B-3 | `src/modules/vuelos/services/cancellation.service.ts` | `quote()` | `:47,54` guarda el `ownerId` del admin; `cancel` valida por `quoteId`+`bookingId` (`:91`). |
| B-4 | `ecommerce/ofertas/ofertas.service.ts`, `ecommerce/ordenes/compras.service.ts` | acceso a oferta ajena | `ofertas.service.ts:692`, `compras.service.ts:111-112` responden 403; las órdenes ya usan 404 (`ordenes.service.ts:251-252`). |
| B-5 | `src/modules/vuelos/ecommerce/common/global-rate-limit.middleware.ts` | `EXEMPT_PATHS` | `:8` incluye `/metrics`. |
| B-6 | `ecommerce/interop/representaciones.ts`, `ecommerce/bff/bff.controller.ts` | `ordenAHal`, descripción de la ruta | `representaciones.ts:270-272` expande pasajeros y contacto; `bff.controller.ts:56-58` dice «sin datos personales». |
| B-7 | `src/modules/vuelos/ecommerce/identidad/identidad.service.ts` | `login()` | `:190` firma `roles` en el JWT; TTL 3600. |
| B-8 | `frontend/src/api/endpoints/admin.ts`, `facturacion-booking.ts`, `trazabilidad.ts`, `features/admin/admin-schemas.ts`; Flutter `admin_reservations_page.dart`, `admin_parts.dart` | nombre de CSV, `todayIso()` | `admin.ts:543`, `facturacion-booking.ts:118`, `trazabilidad.ts:149` `new Date().toISOString().slice(0,10)`; `admin-schemas.ts:8-10,46` día del navegador; Flutter `admin_reservations_page.dart:129`, `admin_parts.dart:262` `toUtc()`. |
| B-9 | `app_flutter/android/app/src/main/AndroidManifest.xml` | `<application>` | `:4-8` sin `allowBackup` ni `dataExtractionRules`. |
| B-10 | `app_flutter/test/contract/api_contract_test.dart` | `_matches`, `_calledByRepositories` | `:22-34` `{}` como comodín de cualquier segmento; `:54-76` solo cuenta rutas literales. |
| B-11 | `CLAUDE.md`, Azure Container Apps `vuelos-api` | escala y región | Producción `minReplicas=1, maxReplicas=1` frente a «`MIN_REPLICAS=0` scales to zero» en la documentación; API en westus y base en brazilsouth. |

## 4. Recomendación de corrección

| ID | Recomendación | Responsable (backend/BD, frontend, infra) |
|---|---|---|
| A-1 | En `JwtAuthGuard` (o en un guard v1 nuevo) rechazar con 403 los tokens `kind === 'service'`, salvo en rutas que declaren scopes; añadir test de integración. | backend |
| A-2 | `npm audit fix` y subir NestJS/Apollo/@graphql-tools, body-parser (vía express), multer, ws, lodash, js-yaml, react-router y zod a versiones parcheadas; correr toda la batería; añadir `npm audit --omit=dev --audit-level=high` como paso de CI. | backend, frontend |
| A-3 | Añadir `_headers` de Netlify (React y Flutter web) con `Content-Security-Policy` (`default-src 'self'`, `connect-src` a la API, `frame-ancestors 'none'`), `X-Content-Type-Options: nosniff`, `Referrer-Policy`; no guardar el pedido completo en `sessionStorage`; a medio plazo, sesión en cookie `HttpOnly`. | frontend, infra |
| M-1 | Publicar la imagen solo con CI en verde (`workflow_run` de CI con `conclusion == success`, o un job `needs`), y dejar de usar `:latest` en `crear.sh`. | infra |
| M-2 | Sustituir «Allow Azure services» por reglas con las IP de salida de la Container App (`properties.outboundIpAddresses`) o usar red privada. | infra |
| M-3 | Documentar y probar una restauración (`az postgres flexible-server restore` a un servidor temporal) y programar un `pg_dump` periódico fuera de la región; considerar geo-redundancia si el plan lo permite. | infra, BD |
| M-4 | Exigir `X-Webhook-Timestamp` dentro de ±5 min, incluirlo en el HMAC y registrar el id del CloudEvent para descartar repeticiones (coordinarlo con Booking). | backend |
| M-5 | Escapar `_` y `%` en el patrón (`LIKE … ESCAPE '\'`) o comparar con `startsWith` exacto; prohibir `_` en nuevos `clientId`. | backend |
| M-6 | Verificar primero la contraseña y responder 401 uniforme; limitar también por correo; bloqueo progresivo en vez de fijo. | backend |
| M-7 | Respuesta uniforme en el registro (aviso por correo si ya existe) o límite de registro por IP. | backend |
| M-8 | Comprobar `activo` del cliente en `PartnerAuthGuard` (con caché corta) o reducir el TTL de los tokens de servicio. | backend |
| M-9 | No devolver el PNR en `verificarBillete` o quitarlo del QR; exigir el apellido completo en la recuperación. | backend |
| M-10 | Subir `STALE_PAYMENT_MS`/`STALE_CLAIM_MS` por encima del timeout máximo de la pasarela o usar fencing token; corregir el comentario de `idempotency.service.ts`. | backend |
| M-11 | Contar los fallos de republicación (cabecera) y enviar a `q.dead_letter` tras N intentos con `nack(…, false, false)`. | backend |
| M-12 | Ejecutar migración y seed como paso separado del despliegue (job de Container Apps) o con advisory lock; registrar el resultado del seed. | infra, backend |
| M-13 | Fijar cada `uses:` a un SHA con comentario de versión (Dependabot para actualizarlos) y declarar `permissions: contents: read` en `ci.yml`. | infra |
| M-14 | Hacer fallar el release si `API_URL` está vacío o si el APK no quedó firmado con la clave real (`steps.signing.outputs.signed == 'true'`). | frontend, infra |
| M-15 | Fallar el build de producción si falta `VITE_API_URL` y actualizar `frontend/.env.example`; usar `TEST_NUMBERS` solo cuando `showTestCards()` sea true (React y Flutter). | frontend |
| B-1 | Publicar los puertos de la demo en `127.0.0.1:` y exigir las variables sin valor por defecto. | infra |
| B-2 | Escribir el JSON en un temporal con `trap 'rm -f …' EXIT`. | infra |
| B-3 | Guardar en la cotización el `ownerId` de la reserva aunque la cree un admin. | backend |
| B-4 | Responder 404 uniforme para ofertas ajenas, como en órdenes. | backend |
| B-5 | Aceptado: el token es fuerte. Si se expone `/metrics` a Internet, aplicarle un límite propio. | backend |
| B-6 | Corregir la descripción de la ruta o recortar `ordenAHal`. | backend |
| B-7 | Aceptado; si se necesita, comprobar los roles en BD para rutas admin. | backend |
| B-8 | Usar el día de Ecuador (`ecuadorDay` en Flutter, `todayEcuador`/`Intl` con `America/Guayaquil` en React). | frontend |
| B-9 | `android:allowBackup="false"` (o reglas que excluyan el almacén seguro). | frontend |
| B-10 | Comparar rutas literales contra la forma del contrato y obligar a que cada llamada use una constante registrada. | frontend |
| B-11 | Actualizar CLAUDE.md y `deploy/azure/README.md` con `minReplicas` 1 (o volver a 0 si se prefiere el ahorro); mantener documentada la latencia entre regiones. | infra |

## 5. Pruebas que deberían repetirse después de corregir

### 5.1 Pruebas existentes que cubren el sistema

- Backend unitarias: `src/modules/vuelos/auth/guards-auditoria.spec.ts`, `common/safe-http.spec.ts`, `common/ticket-qr.spec.ts`, `common/seguridad-http.spec.ts`, `common/acceso-denegado.spec.ts`, `common/schema-compat.spec.ts`, `common/event-schemas.spec.ts`, `common/circuitos.spec.ts`, `common/resiliencia.spec.ts`, `common/tracing.spec.ts`, `esb/rabbitmq.transport.spec.ts`, `ecommerce/common/global-rate-limit.middleware.spec.ts`, `ecommerce/admin/metrics.controller.spec.ts`, `ecommerce/interop/representaciones.spec.ts`, `etl/etl.spec.ts`.
- Backend integración (requiere `TEST_DATABASE_URL`): `src/modules/vuelos/testing/*.integration.spec.ts` (compra y compensación, holds y asientos, propiedad, idempotencia, v2 y contrato v2, BFF, gateway) y `pact-provider.integration.spec.ts`.
- Frontend: `frontend/tests/unit/*` (incl. `api-client-resilience.test.ts`, `cards.test.ts`, `admin-guard.test.tsx`), `frontend/tests/pact/vuelos.pact.ts`, `frontend/e2e/*.e2e.ts`.
- Flutter: `app_flutter/test/**` (incl. `core/api_client_test.dart`, `contract/api_contract_test.dart`, `features/checkout/cards_test.dart`) e `integration_test/app_e2e_test.dart`.
- CI: `.github/workflows/ci.yml` (lint, compatibilidad de eventos, unitarias con cobertura, integración, Pact, frontend, Flutter).

### 5.2 Pruebas a repetir (sugeridas)

**Seguridad**
1. A-1: token `kind:'service'` con `flights:read` contra `POST /api/v1/offers/hold` → 403 (nuevo test de integración).
2. A-2: `npm audit --omit=dev --audit-level=high` en la raíz y en `frontend/` → 0 altas y críticas; luego la batería completa.
3. A-3: `curl -I https://ram-alliance.netlify.app/` → `Content-Security-Policy`, `X-Frame-Options`/`frame-ancestors`, `X-Content-Type-Options`; E2E que inyecte un `<script>` y compruebe que no se ejecuta.
4. M-4: reenviar un webhook firmado con timestamp de hace 10 min → 401.
5. M-5: socios `ram_a` y `ramXa`; el primero lista las suscripciones → no ve las del segundo.
6. M-6: 5 fallos sobre un correo real desde IP distintas → misma respuesta (401) que un correo inexistente.
7. M-7: registro con correo existente y con correo nuevo → misma respuesta.
8. M-8: desactivar el cliente y usar un token emitido antes → 401/403.
9. M-9: `GET /tickets/verificar` con un QR válido → sin `pnr`; recuperación con una sola palabra del apellido → 404.

**Backend y mensajería**
10. M-10: dos compras de la misma oferta separadas más de 120 s con la pasarela bloqueada → una sola autorización activa.
11. M-11: `canal.publish` falso que falla → el mensaje termina en `q.dead_letter` tras N intentos.
12. B-3: cotizar desde el mostrador → la cotización guarda el `ownerId` del cliente.
13. B-4: oferta ajena → 404.
14. B-6: `GET /web/ordenes/{n}` con `Accept: application/hal+json` → descripción coherente con el contenido.

**Infraestructura y despliegue**
15. M-1: push con un test en rojo → no aparece la imagen `:sha` ni cambia `:latest` en GHCR.
16. M-2: `az postgres flexible-server firewall-rule list` → solo las IP de salida de la Container App.
17. M-3: restaurar el backup en un servidor temporal y levantar la API contra él.
18. M-12: dos despliegues seguidos → una sola ejecución de migración en `migrations` y el resultado del seed en los logs.
19. M-13: revisar que todos los `uses:` tengan SHA y que CI pase con `permissions: contents: read`.
20. B-1: `docker compose -f docker-compose.microservicios.yml up` → puertos solo en `127.0.0.1`.
21. B-2: interrumpir `crear.sh` a mitad → no queda `.app.generada.json`.
22. B-11: `az containerapp show … --query properties.template.scale` coincide con la documentación.

**Frontends**
23. M-14: release sin `FLUTTER_API_URL` ni secretos de firma → el workflow falla.
24. M-15: `vite build` sin `VITE_API_URL` → falla; `cards.test.ts` con el flag apagado → `4000000000000002` no produce `tok_declined`.
25. B-8: prueba con reloj fijado a `2026-12-08T01:00:00Z` → nombre de CSV `…-2026-12-07`.
26. B-9: `adb backup` de la app → no incluye el almacén seguro.
27. B-10: ruta falsa `GET clientes/foo` en `kApiEndpoints` → el test de contrato falla.

**Regresión general**
28. `npm run lint`, `npm run build`, `npm test` (con `TEST_DATABASE_URL`), `npm run contract:events:check`; en `frontend/`: `npm run lint`, `npm test`, `npm run test:pact`, `npm run test:e2e`, `npm run build`; en `app_flutter/`: `flutter analyze`, `flutter test`; sondeos de producción de la sección 2.5.
