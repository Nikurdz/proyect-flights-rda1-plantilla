# Plan de implementación: migración del frontend React a Flutter (web, Android, Windows)

- **Fecha:** 2026-11-30
- **Agente:** Claude Code Desktop (plan) → Antigravity / `programador` con `frontend-design` (implementación)
- **Área:** frontend
- **Rama:** `vuelos`

## Objetivo
Reemplazar la SPA React (`frontend/`) por una única app Flutter (`app_flutter/`) que funcione en **web, Android y Windows**, con **paridad 1:1** de las 31 páginas actuales, incluido el back office de ADMIN en las tres plataformas. Se hace **por fases**: React sigue en producción hasta que Flutter alcance la paridad, y entonces se cambia el sitio Netlify principal y se archiva React. El backend NestJS, la base de datos, los contratos y Azure **no cambian**.

## Decisiones tomadas (con el equipo, 2026-11-30)
| Tema | Decisión |
|------|----------|
| Alcance | Solo frontend. El backend NestJS + Postgres queda igual. |
| Plataformas | Web (Netlify), Android y escritorio Windows. Sin iOS, macOS ni Linux. |
| Estrategia | Incremental por módulos, con React y Flutter conviviendo. Cambio cuando haya paridad. |
| Funciones | Paridad 1:1 primero. Posventa y check-in del cliente quedan en una fase opcional (F7). |
| Admin | En todas las plataformas, con diseño adaptable (en Android, tablas → listas o tarjetas). |
| API | REST `/api/v1` actual, con cliente Dart generado desde `contracts/vuelos-ecommerce-openapi.yaml`. Sin GraphQL ni BFF por ahora. |
| Convivencia web | Segundo sitio Netlify para Flutter hasta el cambio. |
| Repositorio | Carpeta nueva `app_flutter/` en este repo, rama `vuelos`. |
| Distribución | APK firmado y `.exe`/MSIX de Windows como artefactos de GitHub Actions (Releases en tags). Sin tiendas. |
| Plazo | Sin fecha fija. Las semanas son estimaciones para una persona. |

## Alcance
- **Incluye:** las 31 rutas actuales (18 públicas, 2 de cliente y 11 de ADMIN) y su lógica de `lib/` (zona Ecuador, reglas de edad y cédula, Luhn y tarjetas de prueba, asientos, estimaciones de vuelo, layout de trazabilidad), marca RAM Alliance con tema claro/oscuro, CI de Flutter, segundo sitio Netlify y cambio final.
- **No incluye:** cambios en el backend (salvo añadir el nuevo origen a `CORS_ORIGINS`), iOS y macOS, tiendas de apps, GraphQL o BFF, ni las páginas huérfanas `AdminProvidersPage` y `AdminNodesHealthPage` (hoy no tienen ruta: se redirigen al dashboard).
- **Opcional, F7:** pantallas de cliente para equipaje extra, cambio de fecha, cancelación con cotización, check-in y boarding pass (el backend ya las tiene).

## Contexto y referencias
Inventario del frontend actual (explorador, 2026-11-30):
- React 18 + Vite 6 + Tailwind 3 + TanStack Query 5 + react-hook-form/zod + react-router 6. Unos 163 archivos y ~18.1k líneas (admin ~5.7k, checkout ~1.7k).
- Rutas: `frontend/src/routes/index.tsx`. Guardas: `routes/guards.tsx` (`RequireCustomer`, `RequireAdmin`).
- Cliente HTTP: `frontend/src/api/client.ts` (fetch, Bearer, `Idempotency-Key`, `x-correlation-id`, `ProblemDetailsError`, 401 → `endSession`, aviso de servidor dormido a los 4 s).
- Sesión: JWT en `sessionStorage` (`vuelos_access_token`), sin refresh, decodificado sin verificar (`lib/session.ts`).
- Componentes difíciles: `SeatMap`/`SeatSelector`, `TicketQr` (qrcode.react), `BoardingPass`, `TraceFlowGraph` + `lib/trace-layout.ts` (SVG), gráficas SVG a mano (`admin/dashboard/charts.tsx`, `LatencyChart.tsx`), tablas con cursor (`useInfiniteQuery`), CSV (`apiBlob`/`saveBlob`), formularios grandes (`PassengerForm`, `PaymentForm`, `BillingForm`, `AdminFlightDialogs`, `AdminReservationsPage`), `window.print()`.
- Marca: tokens en `frontend/src/styles/index.css:11-83`, `tailwind.config.js`, `components/ui/Logo.tsx`, fuente Instrument Sans.
- Pruebas: 30 unitarias (Vitest), 3 e2e (Playwright, API simulada), Pact consumidor `vuelos-frontend` → `contracts/pact/vuelos-frontend-vuelos-api.json`, que verifica el job `backend` de CI.
- Heurísticas de Nielsen: `src/modules/vuelos/docs/RDA2-docs/HEURISTICAS-NIELSEN.md` (la app Flutter debe seguir cumpliéndolas).

## Arquitectura de la app Flutter
- **Estado:** Riverpod 2 (`flutter_riverpod` + `riverpod_annotation`/generador). `AsyncNotifier` reemplaza a React Query: caché por provider, `keepAlive` con expiración de 2 min para imitar `staleTime`, e invalidación tras las mutaciones.
- **Navegación:** `go_router` con `ShellRoute` (layout público y `AdminLayout`), `redirect` para las guardas (cliente, ADMIN), URLs de ruta sin `#` en web (`usePathUrlStrategy`) y las mismas rutas que hoy (`/verificar/:codigo`, `/checkout/:offerId`…) para no romper los QR ya emitidos.
- **HTTP:** `dio` con interceptores: Bearer, `Idempotency-Key`, correlación, traducción de `application/problem+json` a `ProblemDetails` (status, code, invalidParams, correlationId), 401 → cierre de sesión y temporizador de servidor dormido.
- **Cliente generado:** `swagger_parser` (modelos `freezed`/`json_serializable` + clientes `retrofit`) desde `contracts/vuelos-ecommerce-openapi.yaml`. El código generado se versiona y CI comprueba que no esté desactualizado (regenerar + `git diff --exit-code`), igual que `contract:v2:build`. Si el esquema de Nest produce modelos malos, se usan repositorios escritos a mano para esos casos.
- **Modelos y validación:** `freezed`. Los esquemas zod se portan a validadores Dart puros (`core/validation/`) con pruebas unitarias de las mismas reglas.
- **Dinero:** un tipo `Money` con **unidades menores enteras** (como el backend). El string decimal de la API se convierte al entrar y nunca se usa `double`. Así se corrige la doble convención actual (`lib/money.ts` frente a `lib/dashboard.ts`).
- **Tiempo:** paquete `timezone` con `America/Guayaquil` (y `Pacific/Galapagos` si se activa `SHOW_AIRPORT_LOCAL_TIME`). Se portan `formatDateTime`/`formatDay`/`ecuadorDay`/`ecuadorLocalToIso` con `intl` en `es_EC`.
- **Sesión:** almacén abstracto. En web usa `sessionStorage` (mismo comportamiento que hoy, mediante `package:web`); en Android/Windows usa `flutter_secure_storage`. Se decodifica el JWT sin verificar, solo para la interfaz; el backend sigue decidiendo.
- **Configuración:** `--dart-define=API_URL=...` (más `SHOW_TEST_CARDS`, `PUBLIC_WEB_URL` para construir los enlaces de verificación). Sin URL de Render: por defecto la de Azure Container Apps.
- **Estructura:**
  ```
  app_flutter/
    lib/
      core/        api/ (dio, interceptores, problem details, generado/), auth/, config/, router/,
                   theme/ (tokens RAM, claro/oscuro), money/, time/, validation/, widgets/ (ui kit propio)
      features/    search/ results/ checkout/ confirmation/ orders/ account/ experiences/
                   legal/ verify/ admin/{dashboard,orders,reservations,flights,airports,invoices,
                   booking_billing,users,audit,webhooks,observability}
      main.dart
    test/ (unit + widget + golden), integration_test/, web/ (_redirects, index.html), android/, windows/
  ```
  Dentro de cada feature: `data/` (repositorio sobre el cliente generado), `application/` (providers) y `presentation/` (pantallas y widgets).
- **Equivalencias de componentes:**
  | React | Flutter |
  |-------|---------|
  | Tailwind + tokens CSS | `ThemeData` + `ThemeExtension` con los mismos tokens (ink, gold, paper…), escala 1.25 e Instrument Sans incluida como asset (sin red) |
  | lucide-react | `lucide_icons_flutter` |
  | qrcode.react | `qr_flutter` (nivel M) |
  | SVG a mano (gráficas) | `fl_chart`, o `CustomPainter` si hay que replicarlas exactamente |
  | `TraceFlowGraph` + `trace-layout.ts` | `CustomPainter` + `InteractiveViewer` (zoom y desplazamiento), con el algoritmo de layout portado tal cual y sus pruebas |
  | `useInfiniteQuery` + Table | `PaginatedNotifier` con cursor + `DataTable`/`PaginatedDataTable` en pantallas anchas y lista de tarjetas en Android |
  | `apiBlob`/`saveBlob` (CSV) | Web: descarga con `package:web`; Android/Windows: `file_saver`/`share_plus` |
  | `window.print()` | Paquete `printing`: PDF del boarding pass y de las páginas legales (imprimir o compartir en las tres plataformas) |
  | react-hook-form + zod | `Form` + validadores portados (o `reactive_forms` si `PassengerForm` lo pide) |
- **Adaptable:** puntos de corte compacto (<600), medio (600-1024) y ancho (>1024). El admin usa `NavigationRail`/drawer en Android y barra lateral en web/Windows.

## Cambios previstos
| Archivo / módulo | Cambio |
|------------------|--------|
| `app_flutter/` (nuevo) | La app completa. |
| `.github/workflows/ci.yml` | Nuevo job `flutter`: `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`, comprobación del cliente generado y `flutter build web`. |
| `.github/workflows/flutter-release.yml` (nuevo) | `flutter build apk --release` (firmado con keystore en secretos), `flutter build windows` en `windows-latest` (zip o MSIX). Artefactos en cada push; Release en tags `app-v*`. |
| Netlify (panel) | Segundo sitio: base `app_flutter`, build `flutter build web --release --dart-define=API_URL=…`, publicación en `build/web` y `_redirects` SPA. |
| `deploy/azure/` (variables del Container App) | Añadir el origen del segundo sitio a `CORS_ORIGINS`. Android y Windows no envían `Origin`, así que no necesitan CORS. |
| `frontend/` | Se congela para funciones nuevas a partir de F1 (solo correcciones). Se archiva en F6. |
| `CLAUDE.md`, `README.md`, `frontend/README.md`, `docs/RDA3-docs/` | Actualizar en F6: frontend = Flutter, comandos y despliegue. Nuevo `src/modules/vuelos/docs/RDA3-docs/MIGRACION-FLUTTER.md` con las decisiones y la tabla de paridad. |

## Impacto en la API / contrato
Ninguno. Se consumen los mismos endpoints `/api/v1`. Solo cambia la configuración: `CORS_ORIGINS` (y `PUBLIC_WEB_URL` en el cambio final, si cambia el dominio). El Pact consumidor `vuelos-frontend` se mantiene desde React hasta el cambio (ver Riesgos).

## Pasos (fases)
Cada fase termina con la app desplegada en el segundo sitio Netlify y los artefactos de Android/Windows en CI.

0. **F0 · Fundaciones (~1,5 sem).** Crear el proyecto (`flutter create --platforms=web,android,windows --org ec.ramalliance app_flutter`), lints (`very_good_analysis` o `flutter_lints` estricto), generadores (`build_runner`), cliente generado desde el OpenAPI, `dio` + interceptores, almacén de sesión, `go_router` con las guardas, tema RAM claro/oscuro con el logo como `CustomPainter` o SVG (`flutter_svg`), kit de UI propio (botón, campo, tarjeta, insignia de estado, tabla adaptable, estados vacío/cargando/error), `Money`, tiempo Ecuador, CI, segundo sitio Netlify y CORS. Para comprobar la cadena completa: login de invitado → `GET /localidades` en las tres plataformas.
1. **F1 · Viajero: búsqueda → compra (~3 sem).** `/`, `/resultados`, `/checkout/:offerId` (pasajeros con reglas de edad y cédula, asientos con `SeatMap` en estados AVAILABLE/HELD/OCCUPIED, facturación, pago simulado con Luhn y tarjetas de prueba, Idempotency-Key reutilizada por intento), `/confirmacion/:orderNumber` (QR, boarding pass, PDF), `/recuperar-orden` y `/verificar/:codigo`. Es el MVP: la compra completa como invitado en web, Android y Windows.
2. **F2 · Cuenta (~1 sem).** `/login`, `/registro`, `/verificar-correo`, `/mis-ordenes` (con cursor) y `/mi-cuenta`. Navegación de cabecera por tipo de sesión.
3. **F3 · Experiencias y contenido (~1 sem).** `/experiencias`, `/experiencias/:id` (reserva con Idempotency-Key y `validateTaxId`), `/mis-experiencias` (con guarda explícita para cliente o invitado, corrigiendo la falta de guarda que tiene hoy), las 5 páginas legales y de ayuda, y el 404.
4. **F4 · Admin I: ventas y operación (~2 sem).** `AdminLayout` adaptable, `dashboard` (gráficas), `ordenes`, `reservas` (mostrador: check-in, cotización y cancelación), `vuelos` (diálogos de crear, editar, cancelar y reprogramar, con estimaciones Haversine) y `aeropuertos` (con `confirmar: true`).
5. **F5 · Admin II: finanzas y sistema (~2,5 sem).** `facturacion`, `facturacion-booking` (resumen + CSV), `usuarios` (roles, `LAST_ADMIN`), `auditoria` (trazabilidad: línea de tiempo con cursor, CSV, flujo y mapa con `TraceFlowGraph`), `webhooks` y `observabilidad` (latencias). Se revisa cada pantalla en un ancho de Android.
6. **F6 · Endurecimiento y cambio (~1,5 sem).** Pasar de nuevo las heurísticas de Nielsen y la accesibilidad (`Semantics`, contraste, foco con teclado en web y Windows), rendimiento web (renderer `skwasm`/CanvasKit, tamaño del bundle, `--wasm` si es compatible), e2e en `integration_test`, tabla de paridad completa. Después: el sitio Netlify principal pasa a apuntar a `app_flutter`, se ajustan `CORS_ORIGINS`/`PUBLIC_WEB_URL`, se mueve `frontend/` a `legacy/frontend-react/` (o se elimina con un tag `react-final`), se decide el Pact (ver Riesgos) y se actualiza la documentación.
7. **F7 · Opcional: posventa y check-in del cliente.** Pantallas sobre los endpoints existentes (equipaje, cambio de fecha, cotización y cancelación, check-in y boarding passes). Necesita su propio plan.

**Total estimado:** ~12-13 semanas para una persona (F0-F6).

## Riesgos y decisiones abiertas
- **Pact consumidor:** el soporte de Pact en Dart es limitado (`pact_dart`, basado en FFI). Opciones: (a) mantener el Pact de React solo hasta el cambio y después sustituirlo por la validación de los mocks de `integration_test` contra el OpenAPI; (b) adoptar `pact_dart` y conservar el contrato `vuelos-frontend` (ojo: cambiar el consumidor afecta a la verificación del proveedor en el job `backend`). **Recomendado: (a).** Hay que decidirlo antes de F6.
- **Flutter Web:** la primera carga pesa más que con Vite (CanvasKit ~1,5-2 MB). Se acepta para el curso, se mide en F6 y se muestra un cargador mientras tanto. El SEO no importa (es una SPA de compra).
- **Tablas del admin en Android:** son 11 páginas pensadas para pantallas anchas. El diseño de lista o tarjetas de cada tabla consume parte de F4/F5 y no puede posponerse.
- **Calidad del OpenAPI generado por Nest:** respuestas sin esquema o `oneOf` pueden producir modelos pobres. Se mitiga con repositorios escritos a mano para esos endpoints y, si hace falta, mejorando los decoradores de Swagger en el backend (fuera de este plan).
- **Firma de Android:** el keystore va en los secretos de GitHub. Si se pierde, los APK posteriores no se pueden instalar encima de los anteriores.
- **Windows:** MSIX sin certificado de confianza genera avisos de SmartScreen. Para el curso basta un zip del `.exe` (o MSIX autofirmado documentado).
- **Desarrollo local con Android:** el emulador llega al host en `10.0.2.2:3000`, y para `http` de desarrollo hace falta `network_security_config` solo en el flavor de depuración.
- **Dos frontends a la vez:** durante F1-F5, toda función nueva del producto debe hacerse en Flutter (React congelado). Si no, la paridad nunca llega.
- **Roles:** según `AGENTES.md`, el frontend es de Antigravity. Este plan lo redacta Claude Code y lo implementan Antigravity o el agente `programador` con `frontend-design`.

## Verificación
- **Por fase:** `flutter analyze` sin avisos, `flutter test` en verde (portar los 30 unitarios de `frontend/tests/unit` como pruebas Dart de las mismas reglas: edades, cédula, Luhn, asientos, layout de trazabilidad, estimaciones, dinero y zona horaria), pruebas de widgets de los formularios clave y goldens del boarding pass y el SeatMap.
- **e2e:** `integration_test` con la API simulada por un adaptador de `dio`, con los mismos 3 escenarios de Playwright (compra de invitado, etc.), en web (Chrome) y Windows en CI. Más una prueba manual en un emulador Android.
- **Contra el backend real:** compra completa de invitado y de cliente contra la API local (`npm run start:dev` + `seed:vuelos`) en las tres plataformas. Comprobar que el pedido aparece en `/admin/ordenes` y en la trazabilidad.
- **Criterio de terminado (F6):** tabla de paridad 31/31 en verde en las tres plataformas, Nielsen revisado, sitio principal en Flutter, APK y Windows publicados como Release, React archivado y documentación actualizada.

## Estado (actualizado 2026-11-30)

| Fase | Estado |
|------|--------|
| F0 · Fundaciones | Hecha |
| F1 · Viajero: búsqueda a compra | Hecha |
| F2 · Cuenta | Hecha |
| F3 · Experiencias y contenido | Hecha |
| F4 · Admin I: ventas y operación | Hecha |
| F5 · Admin II: finanzas y sistema | Hecha |
| F6 · Endurecimiento y preparación del cambio | **Hecha, sin ejecutar el cambio** |
| F6 · El cambio (sitio principal, archivo de React) | **Pendiente**: runbook escrito, no ejecutado |
| F7 · Posventa y check-in del cliente (opcional) | Sin empezar |

**Paridad:** las 31 rutas están migradas (tabla en [`RDA3-docs/MIGRACION-FLUTTER.md`](../RDA3-docs/MIGRACION-FLUTTER.md)). Verificación por pruebas de widgets (1280 y 360 px), 4 escenarios e2e sobre la app real de Windows y comprobación manual en Chrome. **Falta** la prueba en un Android real o emulador.

**Riesgos del plan resueltos en F6:**

- **Pact consumidor:** se tomó la opción (a). El Pact de React se mantiene hasta el cambio; Flutter usa `test/contract/api_contract_test.dart`, que comprueba que las 65 operaciones que usa la app existen en `contracts/vuelos-ecommerce-openapi.yaml` (resultado: ninguna ausente). Qué cambia en el job `backend` de CI al retirar React: ver §8 y el paso 8 del runbook.
- **Flutter Web, peso de la primera carga:** medido (JS y wasm), compilación `--wasm` con caída a JS, fuentes de Lucide sin uso retiradas y cargador de marca. Cifras en §9 del documento de migración.
- **Heurísticas de Nielsen y accesibilidad:** revisadas una a una; corregidos objetivos táctiles, desbordes con texto 1,3×, enlace de salto, orden de Tab y Escape en los diálogos de administración.

**Cambios respecto a lo previsto:** además de los pasos de F6, se corrigieron cinco defectos hallados al probar en navegador y con las pruebas e2e (mapa de asientos, anclas de `/ayuda`, símbolos sin fuente, trazabilidad, cambio de ruta tras el pago); detalle en §5 del documento de migración. El cliente de la API se escribió a mano (decisión de F0, ver `app_flutter/README.md`).

**Siguiente:** ejecutar el runbook (§11), tras la prueba manual en Android y Windows.
