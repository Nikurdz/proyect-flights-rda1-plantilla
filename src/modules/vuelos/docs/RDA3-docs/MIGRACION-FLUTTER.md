# Migración del frontend React a Flutter (web, Android y Windows)

Documento de cierre de la fase **F6 · Endurecimiento y preparación del cambio** del plan [`planes/2026-11-30-migracion-frontend-flutter.md`](../planes/2026-11-30-migracion-frontend-flutter.md). Recoge las decisiones, la arquitectura, la tabla de paridad 31/31, las diferencias deliberadas con React, las cifras de rendimiento web, la accesibilidad, la decisión sobre el Pact y el **runbook del cambio**, que está escrito pero **no se ha ejecutado**.

Todas las rutas son relativas a la raíz del repositorio. La app está en `app_flutter/` (su guía de uso es [`app_flutter/README.md`](../../../../../app_flutter/README.md)); el frontend React sigue en `frontend/` y en producción hasta el cambio.

## 1. Resumen

- **Qué es:** una sola app Flutter (Flutter 3.50.1, Dart 3.14) que reemplaza la SPA React. Mismo backend NestJS `/api/v1`, misma base de datos, mismos contratos. Backend, base de datos y Azure no cambian.
- **Qué cubre:** las 31 rutas de React (18 públicas, 2 de cliente, 11 de administración) en web, Android y Windows, con la marca RAM Alliance en claro y oscuro.
- **Estado:** F0 a F6 hechas. F6 corrige los defectos hallados al probar en el navegador, endurece accesibilidad y teclado, mide y optimiza la web, añade pruebas e2e en Windows y el test de contrato con el OpenAPI, y deja preparado el cambio. **El cambio (apuntar el sitio principal a Flutter, archivar React) no se ha ejecutado.**
- **Pruebas:** 547 pruebas de Dart (unitarias, de widgets y de accesibilidad), 4 escenarios e2e sobre la app real de Windows, `flutter analyze` sin avisos y `dart format` sin cambios.

## 2. Decisiones (del plan, 2026-11-30)

| Tema | Decisión |
|------|----------|
| Alcance | Solo frontend. El backend NestJS + Postgres queda igual. |
| Plataformas | Web (Netlify), Android y escritorio Windows. Sin iOS, macOS ni Linux. |
| Estrategia | Incremental por módulos, con React y Flutter conviviendo. Cambio cuando haya paridad. |
| Funciones | Paridad 1:1 primero. Posventa y check-in del cliente quedan en una fase opcional (F7). |
| Admin | En todas las plataformas, con diseño adaptable (en Android, tablas a tarjetas). |
| API | REST `/api/v1` actual. Sin GraphQL ni BFF por ahora. El cliente se escribió a mano (ver §3), porque `swagger_parser` no valida el OpenAPI que genera Nest. |
| Convivencia web | Segundo sitio Netlify para Flutter hasta el cambio. |
| Repositorio | Carpeta `app_flutter/` en este repo, rama `vuelos`. |
| Distribución | APK firmado y zip de Windows como artefactos de GitHub Actions (Releases en tags `app-v*`). Sin tiendas. |
| Pact | Opción (a): el Pact de React se mantiene hasta el cambio; Flutter usa un test de contrato contra el OpenAPI (ver §8). |

## 3. Arquitectura

- **Estado y datos:** Riverpod 3 (`flutter_riverpod`), `dio` con interceptores (Bearer, `Idempotency-Key`, correlación, `application/problem+json` a `ProblemDetails`, 401 a cierre de sesión, aviso de servidor despertando a los 4 s). Un error de la API se muestra enseguida con «Reintentar» (`ProviderScope(retry: null)`).
- **Navegación:** `go_router` con dos `ShellRoute` (`PublicShell`, `AdminShell`), guardas en `core/router/guards.dart`, URLs sin `#` en web y las mismas rutas que React (los QR ya emitidos apuntan a `/verificar/:codigo`).
- **Modelos y dinero:** `freezed` + `json_serializable` (los `*.g.dart` y `*.freezed.dart` se versionan y CI comprueba que no haya diferencias). El dinero es `Money` en unidades menores enteras, nunca `double`.
- **Tiempo:** instantes en UTC; la interfaz muestra y escribe hora de Ecuador (`America/Guayaquil`), como React.
- **Sesión:** JWT decodificado sin verificar solo para la interfaz; la API autoriza. Web: `sessionStorage`; Android/Windows: `flutter_secure_storage`.
- **Tema y fuente:** tokens RAM claro/oscuro como `ThemeExtension`; Instrument Sans empaquetada (sin red) más una fuente de respaldo de símbolos (§5, defecto 1c).
- **Estructura:** `lib/core/` (api, auth, config, router, theme, money, time, widgets) y `lib/features/` (search, results, checkout, orders, account, experiences, legal, home, admin) con `data/`, `application/` y `presentation/`.
- **Registro de operaciones de la API:** `lib/core/api/api_endpoints.dart` (`kApiEndpoints`), la lista (método, ruta) de lo que consume la app; la comprueba el test de contrato (§8).
- **Puntos de corte:** compacto < 600, medio 600-1024, ancho > 1024. El admin usa cajón en compacto, riel en medio y barra lateral en ancho; las tablas pasan a tarjetas en compacto.

## 4. Tabla de paridad 31/31

Leyenda de la columna **Verificado**:

- **W-ancho / W-compacto:** pruebas de widgets en la VM de Dart con una ventana de 1280 px y de 360 px (cubre los dos diseños de cada pantalla; no es un dispositivo real).
- **Win:** escenario e2e sobre la app real de Windows (`integration_test/`, API simulada).
- **Chrome:** comprobado a mano en Chrome real (compilación web, wasm).
- **APK:** el APK `release` compila; **no se ha probado en un emulador ni en un teléfono** en esta fase (el diseño compacto se verifica con las pruebas a 360 px).

| # | Ruta React | Pantalla Flutter | Verificado | Tests (en `app_flutter/test/`) |
|---|-----------|------------------|-----------|-------------------------------|
| 1 | `/` | `HomePage` + `SearchForm` | W-ancho, W-compacto, Win, Chrome | `features/home_page_test`, `features/search_flow_test`, `features/e2e_scenarios_test`, `accessibility/accessibility_test` |
| 2 | `/resultados` | `ResultsPage` | W-ancho, W-compacto, Win | `features/search_flow_test`, `features/search_and_checkout_logic_test`, `features/e2e_scenarios_test` |
| 3 | `/checkout/:offerId` | `CheckoutPage` (pasajeros, asientos, facturación, condiciones, pago) | W-ancho, W-compacto (360 px), Win | `features/purchase_flow_test`, `features/checkout/*` (pasajeros, reglas, tarjetas, pago, asientos, mapa), `features/e2e_scenarios_test`, `accessibility/accessibility_test` |
| 4 | `/confirmacion/:orderNumber` | `ConfirmationPage` (pases, QR, PDF) | W-ancho, W-compacto, Win | `features/purchase_flow_test`, `features/e2e_scenarios_test`, `accessibility/accessibility_test` |
| 5 | `/recuperar-orden` | `RetrieveOrderPage` | W-ancho, W-compacto | `features/purchase_flow_test` |
| 6 | `/experiencias` | `ExperiencesPage` | W-ancho, W-compacto | `features/experiences/experiences_flow_test` |
| 7 | `/experiencias/:id` | `ExperienceDetailPage` + `ReservationForm` | W-ancho, W-compacto | `features/experiences/*` |
| 8 | `/mis-experiencias` | `MyExperiencesPage` | W-ancho, W-compacto | `features/experiences/experiences_flow_test`, `core/guards_test` |
| 9 | `/login` | `LoginPage` | W-ancho, W-compacto, Win (redirección desde rutas protegidas) | `features/account/account_flow_test`, `core/guards_test`, `features/e2e_scenarios_test` |
| 10 | `/registro` | `RegisterPage` | W-ancho, W-compacto | `features/account/*` |
| 11 | `/verificar-correo` | `VerifyEmailPage` | W-ancho, W-compacto | `features/account/account_flow_test` |
| 12 | `/mis-ordenes` (cliente) | `OrderHistoryPage` | W-ancho, W-compacto, Win (guarda) | `features/account/account_flow_test`, `core/guards_test`, `features/e2e_scenarios_test` |
| 13 | `/mi-cuenta` (cliente) | `ProfilePage` | W-ancho, W-compacto | `features/account/account_flow_test`, `core/guards_test` |
| 14 | `/verificar/:codigo` | `VerifyTicketPage` | W-ancho, W-compacto | `features/purchase_flow_test` |
| 15 | `/transparencia` | `LegalPage` | W-ancho, W-compacto | `features/legal/legal_test` |
| 16 | `/condiciones-transporte` | `LegalPage` | W-ancho, W-compacto | `features/legal/legal_test` |
| 17 | `/terminos` | `LegalPage` | W-ancho, W-compacto | `features/legal/legal_test` |
| 18 | `/privacidad` | `LegalPage` | W-ancho, W-compacto | `features/legal/legal_test` |
| 19 | `/ayuda` (+ anclas `#cuenta`, `#contacto`…) | `LegalPage` | W-ancho, W-compacto, Chrome (`/ayuda#cuenta`) | `features/legal/legal_test` |
| 20 | `*` (404) | `NotFoundPage` | W-ancho, W-compacto | `features/home_page_test`, `features/legal/legal_test` |
| 21 | `/admin/dashboard` | `AdminDashboardPage` | W-ancho, W-compacto | `features/admin/admin_sales_pages_test`, `admin_widths_test`, `dashboard_format_test` |
| 22 | `/admin/ordenes` | `AdminOrdersPage` | W-ancho, W-compacto | `features/admin/admin_sales_pages_test`, `admin_widths_test`, `accessibility/accessibility_test` |
| 23 | `/admin/reservas` | `AdminReservationsPage` | W-ancho, W-compacto | `features/admin/admin_sales_pages_test`, `reservas_logic_test`, `admin_widths_test` |
| 24 | `/admin/vuelos` | `AdminFlightsPage` + diálogos | W-ancho, W-compacto | `features/admin/admin_operation_pages_test`, `flight_estimates_test`, `admin_widths_test` |
| 25 | `/admin/aeropuertos` | `AdminAirportsPage` | W-ancho, W-compacto | `features/admin/admin_operation_pages_test`, `admin_widths_test`, `accessibility/accessibility_test` |
| 26 | `/admin/usuarios` | `AdminUsersPage` | W-ancho, W-compacto | `features/admin/admin_system_pages_test`, `admin_widths_test` |
| 27 | `/admin/facturacion` | `AdminInvoicesPage` | W-ancho, W-compacto | `features/admin/admin_finance_pages_test`, `admin_widths_test` |
| 28 | `/admin/facturacion-booking` | `AdminBookingBillingPage` | W-ancho, W-compacto | `features/admin/admin_finance_pages_test`, `admin_widths_test` |
| 29 | `/admin/auditoria` | `AdminAuditPage` + `TraceFlowGraph` | W-ancho, W-compacto | `features/admin/admin_system_pages_test`, `trace_layout_test`, `admin_widths_test` |
| 30 | `/admin/webhooks` | `AdminWebhooksPage` | W-ancho, W-compacto | `features/admin/admin_system_pages_test`, `admin_widths_test` |
| 31 | `/admin/observabilidad` | `AdminObservabilityPage` | W-ancho, W-compacto | `features/admin/admin_system_pages_test`, `admin_widths_test` |

`/admin` redirige a `/admin/dashboard`, y `/admin/proveedores` y `/admin/salud` también (como React). `AdminProvidersPage` y `AdminNodesHealthPage` no se migran: React ya no las enlaza.

**Pruebas sin ruta propia que respaldan varias filas:** `core/` (dinero, tiempo, sesión, cliente de la API y problemas, guardas, **cobertura de la fuente** y **contraste de los tokens**), `contract/api_contract_test` (§8), `accessibility/accessibility_test` (§7) y los 4 escenarios de `integration_test/app_e2e_test.dart` (§6).

**Lo que falta para marcar «verificado en las tres plataformas» sin reservas:** Android real (emulador o teléfono) y Windows real fuera de los 4 escenarios (`flutter run -d windows` contra la API local). Es la prueba manual que el plan pide antes del cambio (ver §10, lista previa).

## 5. Defectos corregidos en F6

### 1a. El mapa de asientos atrapaba la rueda del ratón

`SeatSelector` envolvía el `SeatMap` en un `SingleChildScrollView` con altura máxima de 448 px: con el puntero sobre el mapa la rueda desplazaba el mapa y no la página. Ahora el mapa **crece a su alto natural** y no tiene desplazamiento propio (`features/checkout/presentation/seat_selector.dart`); el desplazamiento es siempre el de la página, también en compacto. (El mapa del administrador sigue en un diálogo con su propio scroll, que es lo que se espera allí.)

### 1b. `/ayuda#cuenta` perdía el `#` y no se desplazaba

La estrategia de URL por defecto de Flutter web (`usePathUrlStrategy`) descarta el fragmento al abrir la URL. Ahora se instala `PathUrlStrategy(..., includeHash: true)` (`core/router/url_strategy*.dart`, con importación condicional para Android y Windows) y `LegalPage` reintenta el desplazamiento unos fotogramas hasta que la sección existe (`features/legal/legal_page.dart`). **Comprobado en Chrome real:** `http://localhost/ayuda#cuenta` conserva la URL con `#cuenta` y se desplaza a «Mi cuenta». Vale también para `/transparencia#familias`.

### 1c. Símbolos que Instrument Sans no trae

La fuente empaquetada es un subconjunto latino. Se buscaron en `lib/` los caracteres no latinos: `–` `—` `•` `…` `›` `−` están en la fuente; **faltaban `→` (11 usos: rutas «UIO → GYE», flujos de trazabilidad) y `≥` (1 uso: «≥ 90 %»)**; `U+FEFF` es la marca BOM de los CSV y no se dibuja. Instrument Sans no tiene esos glifos (se comprobó también en el `woff2` original de Fontsource), así que se empaquetó una fuente de respaldo: `assets/fonts/SymbolsFallback-Regular.ttf` (4,4 KB), un subconjunto de **DejaVu Sans** (licencia libre Bitstream Vera/DejaVu, `assets/fonts/DejaVu-LICENSE.txt`) con flechas, `≥ ≤ ≠ ≈`, marcas `✓ ✗`, `×`, `·`, `…`. Se declara como familia `SymbolsFallback` y entra en `fontFamilyFallback` de todos los estilos (`ramStyle` y el tema). Ya no hay «tofu» en Android ni Windows sin red.

**Test:** `test/core/font_coverage_test.dart` lee el `cmap` de los dos TTF y recorre **todo carácter no ASCII de `lib/`**: si una cadena usa un símbolo que ninguna fuente dibuja, falla indicando el archivo. La lista cubierta queda así garantizada y se mantiene sola.

### 1d. Trazabilidad: aristas que tapaban nodos y botón de flujo oculto

- **Mapa general:** una arista entre nodos no contiguos (p. ej. API Vuelos a Webhooks con Pagos en medio) se dibujaba recta y tapaba la etiqueta del nodo intermedio. `placeEdges` (`features/admin/domain/trace_layout.dart`) ahora comprueba si el trazo directo toca otro nodo: si es así, en la **misma columna** lo rodea por un **carril lateral** (cada arista siguiente usa un carril más afuera; la columna derecha usa el lado izquierdo para no salirse del lienzo) y entre **columnas distintas** pasa por la **franja libre entre dos filas**. Las flechas entre nodos contiguos no cambian. Pruebas nuevas en `trace_layout_test.dart` (5 casos: carril, carriles distintos para ida y vuelta, contiguos sin cambio, cliente a externo sin cruzar la columna central, columna derecha).
- **Línea de tiempo:** «Ver flujo de <número>» y «Ver flujo de la solicitud» salen ahora **junto a los filtros** (junto a «Buscar» y «Limpiar») cuando hay `numero` o `correlationId`. «Ver flujo» de cada fila pasa a la **primera columna**, bajo la fecha, y se elimina la columna final «Flujo»; la columna **Resumen** es la más ancha y puede ocupar varias líneas. El ancho mínimo de la tabla baja de 1216 a 1160 px.

### Defecto extra hallado con las pruebas e2e: pago aprobado y cambio de ruta

Al correr la compra de invitado en la app real de Windows con una API que **tarda en responder** (como en producción), `PaymentForm` hacía `setState(_paying = false)` en el mismo fotograma en que el router cambiaba a la confirmación; en depuración eso descuadraba el árbol de render (`_debugRelayoutBoundaryAlreadyMarkedNeedsLayout`, repetido en cada fotograma). Con respuestas instantáneas no se veía. Ahora el formulario suelta el indicador de carga y **espera a que termine ese fotograma para navegar** (`features/checkout/presentation/payment_form.dart`), y un indicador `_succeeded` impide un segundo envío. Lo cubre `test/features/e2e_scenarios_test.dart`, que simula 1,5 s de latencia en la compra. Es una aserción de depuración: no se vio efecto en usuarios, pero la reconstrucción en pleno cambio de ruta era frágil.

## 6. Pruebas e2e en `integration_test/`

Los 3 archivos de Playwright (`frontend/e2e/*.e2e.ts`) se portaron a **4 escenarios** (la compra de invitado y las rutas protegidas se mantienen; las rutas protegidas son dos):

| Playwright | Escenario Flutter |
|-----------|-------------------|
| `busqueda.e2e.ts` | Desde la home: elegir ruta, buscar y ver los vuelos con hora de Ecuador (14:30 UTC = 09:30) |
| `compra-invitado.e2e.ts` | De la búsqueda a la confirmación con el código de reserva (sesión de invitado, oferta, pasajeros con cédula válida, facturación, condiciones, pago, PNR `RAMX7K`; el cuerpo de la compra lleva un token de pasarela y **nunca** el número de tarjeta) |
| `rutas-protegidas.e2e.ts` | `/admin` y `/mis-ordenes` sin sesión redirigen a `/login?next=…` |

- **API simulada:** `test/support/e2e_api.dart` (`E2eApi`) hace lo que `mockApi` con `page.route`: responde con los fixtures (`test/support/e2e_fixtures.dart`, copia de `frontend/e2e/fixtures/*.json` como constantes), anota cada llamada y cuerpo, y responde 404 a lo que no está simulado. Se inyecta con un adaptador fake de `dio`.
- **Mismos escenarios, dos arneses:** se definen una vez (`test/support/e2e_scenarios.dart`) y los corren `integration_test/app_e2e_test.dart` (app real en Windows) y `test/features/e2e_scenarios_test.dart` (VM, rápido, también en Linux).
- **Cómo correrlos:** `cd app_flutter && flutter test integration_test -d windows` (necesita Visual Studio con «Desarrollo para el escritorio con C++»). Duran unos 15 s tras compilar.
- **CI:** job `flutter-e2e` (`windows-latest`) en `.github/workflows/ci.yml`.
- No se hizo la variante en Chrome (`-d chrome` exige `chromedriver`); el navegador se cubrió con la comprobación manual de §9.

## 7. Accesibilidad y heurísticas de Nielsen

### Pruebas añadidas (`test/accessibility/accessibility_test.dart`, `test/core/contrast_test.dart`)

- **Guías de Flutter (`meetsGuideline`)** en cuatro pantallas clave: inicio, checkout (pasajeros), confirmación y administración de órdenes: `androidTapTargetGuideline` (48 px, en compacto 360 px), `labeledTapTargetGuideline` y `textContrastGuideline`. La guía de contraste mide una captura a 1 px por punto lógico, donde el texto fino de 14 px nunca llena un píxel y da falsos «3:1»; por eso esa prueba se corre con el texto ampliado a 3×, donde mide el color real.
- **Contraste AA de los tokens, calculado** (`contrast_test.dart`): todos los pares texto/fondo que dibuja la app, en claro y oscuro (`ink`, `muted`, `goldText`, `onGold` sobre `gold`, `success`, `danger`, `warning` y sus fondos suaves…) ≥ 4,5:1; borde de controles y relleno dorado ≥ 3:1. **Todos cumplen; no hubo que cambiar ningún token.**
- **Texto al 130 %** (`textScaler` 1,3) en inicio, checkout, confirmación y administración de órdenes, a 1280 y 360 px, sin desbordes.
- **Teclado:** orden de Tab (enlace de salto, cabecera, contenido), Enter en el enlace de salto y en una ruta frecuente, y Escape para cerrar el diálogo de tarifas y los de administración.

### Hallazgos y correcciones

| Hallazgo | Corrección |
|----------|-----------|
| Objetivos táctiles por debajo de 48 px en compacto: el logo (36 px de alto), «Ida y vuelta»/«Solo ida» (44), «Invertir origen y destino» (44) y el selector de tema (40) | `context.minTouch` (48 en compacto, 44 en puntero, `core/widgets/breakpoints.dart`) en esos controles y en el alto mínimo de `RamButton` |
| `SeatLegend`: «Más espacio o salida de emergencia» desbordaba a 360 px con texto 1,3× | El texto va en `Flexible` |
| Confirmación: el número de boleto electrónico desbordaba 8,7 px a 360 px con texto 1,3× | `Flexible` y alineación a la derecha |
| Cabecera: con texto 1,3× la navegación en línea no cabía en 1280 px (91 px de desborde en la vista de administración) | La navegación va en línea solo si `ancho / escala >= 1100`; si no, pasa al menú |
| **No había «Saltar al contenido»** (React lo tiene) | `SkipLink` (`core/widgets/skip_link.dart`): primer elemento al tabular, oculto hasta recibir el foco, lleva el foco al contenido. En `PublicShell` y `AdminShell` |
| **Orden de Tab invertido**: el contenido se recorría antes que la cabecera, y el pie antes que el enlace de salto | `FocusTraversalGroup` con `OrderedTraversalPolicy` en `PublicShell`: enlace de salto, cabecera, contenido, pie. Nota: el foco inicial de Flutter está en el ámbito de la ruta, así que el primer Tab entra al contenido y Mayús+Tab sube a la cabecera |
| **Escape no cerraba los diálogos de administración** (`showDialog` con `barrierDismissible: false` lo ignora; React sí lo cierra) | `showAdminDialog` añade `CallbackShortcuts` (Escape a `maybePop`) y toma el foco si ningún campo lo tiene. El diálogo de cambio de precio sigue sin cerrarse con Escape a propósito (exige una decisión) |
| `/ayuda#cuenta` sin desplazamiento ni ancla | Ver §5, 1b |

### Recorrido de `HEURISTICAS-NIELSEN.md` en la app Flutter

| Heurística | Estado en Flutter |
|-----------|------------------|
| **H1** Visibilidad del estado | Cumple: `Stepper` con «Paso N», cuenta atrás con avisos solo en los umbrales (región viva), esqueletos con etiqueta, banner de servidor despertando, resultados con `SnackBar` (región viva). |
| **H2** Mundo real | Cumple: todo en español, códigos de la API traducidos, dinero en dólares, hora de Ecuador, pase de abordar. |
| **H3** Control y libertad | Cumple tras corregir Escape en los diálogos de administración. «¿Salir de la compra?» deja «Seguir comprando» como primera acción. |
| **H4** Consistencia | Cumple tras añadir el enlace de salto; un solo juego de tokens y componentes, «Reintentar» en todos los errores. |
| **H5** Prevención de errores | Cumple: validación previa (edad por tipo, cédula, Luhn), botón desactivado con el motivo escrito, `Idempotency-Key` y bloqueo de doble envío. |
| **H6** Reconocer | Cumple: aeropuertos por ciudad con todo el catálogo, resumen siempre visible, «Usar datos del pasajero 1». |
| **H7** Flexibilidad | Cumple tras corregir el orden de Tab y añadir el enlace de salto; Tab/Enter/Escape verificados con pruebas. |
| **H8** Minimalismo | Cumple: una acción principal por pantalla. |
| **H9** Recuperarse de errores | Cumple: `ProblemAlert` con mensaje en español, «Reintentar» y el id de correlación. |
| **H10** Ayuda | Cumple tras corregir las anclas de `/ayuda`. |

**Límites honestos:** no se probó con un lector de pantalla real (TalkBack, NVDA); las etiquetas semánticas se verifican con las guías de Flutter y con lecturas del árbol de semántica en las pruebas. Las gráficas y el grafo de la trazabilidad tienen tabla o lista equivalente con el mismo contenido y cada flecha se anuncia, pero no se auditaron con lector real. El resto de las pantallas de administración no tiene todavía una prueba `meetsGuideline` propia: se cubren las cuatro clave que pidió el plan.

## 8. Contrato: decisión sobre el Pact

**Decisión (opción a del plan):** el Pact consumidor de React (`vuelos-frontend`) se mantiene **hasta el cambio**. Para Flutter no se adopta `pact_dart` (soporte limitado, basado en FFI); en su lugar hay un test Dart contra el OpenAPI.

**Test de contrato** (`app_flutter/test/contract/api_contract_test.dart`, paquete `yaml` como `dev_dependency`):

1. Lee `contracts/vuelos-ecommerce-openapi.yaml` y comprueba que cada (método, ruta) de `kApiEndpoints` existe en el contrato, normalizando `/api/v1` y los parámetros (`{id}`, `{vueloId}` y `$id` valen lo mismo; `clientes/me` encaja con `clientes/{id}`).
2. Comprueba que `kApiEndpoints` **coincide exactamente** con lo que llaman los repositorios (`lib/**/data/*.dart`: `_api.get/post/getText('…')` y `_api.request('MÉTODO', '…')`): una llamada nueva sin registrar, o un registro que nadie llama, hace fallar el test. La exploración se limita a los archivos `data/`, que son los únicos que hablan con la API.

**Resultado: las 65 operaciones que usa la app existen en el contrato; no falta ninguna ruta.** (Un contrato generado y no editado a mano.)

**Qué cambia en el cambio (ver runbook, paso 8):** el job `backend` de CI verifica `contracts/pact/vuelos-frontend-vuelos-api.json` (`npm run test:pact:provider`, `src/modules/vuelos/testing/pact-provider.integration.spec.ts`). Ese archivo es un artefacto versionado, así que **sigue verificándose aunque se retire `frontend/`**, pero ya no se regenera: queda congelado en lo último que hizo React. Cuando se decida retirarlo hay que quitar a la vez el archivo del pacto, el spec del proveedor, el script `test:pact:provider`, el paso de CI y la dependencia `@pact-foundation/pact`; esos cambios tocan `src/` y `package.json` y son del dueño del backend. Mientras tanto la garantía para Flutter es el test de contrato, que corre en el job `flutter`.

## 9. Rendimiento web

Medido con `flutter build web --release` (JS) y `--wasm` en esta máquina (Windows 11, Flutter 3.50.1), con `gzip -9` como aproximación de lo que sirve Netlify (que comprime con gzip o brotli; brotli sale algo menor).

| | JS (dart2js + CanvasKit) | wasm (dart2wasm + skwasm) |
|---|---|---|
| Tiempo de compilación | 78 s | 102 s |
| Código de la app | `main.dart.js` 6,35 MB (**1,69 MB gz**) | `main.dart.wasm` 4,89 MB (**1,69 MB gz**) + `main.dart.mjs` 8 KB |
| Motor de dibujo | `canvaskit.wasm` 7,32 MB (**2,93 MB gz**); la variante `chromium/` 5,46 MB (**2,08 MB gz**) | `skwasm.wasm` 3,61 MB (**1,55 MB gz**) |
| Código + motor (gz) | 3,8 MB (Chromium) a 4,6 MB | **3,27 MB** (un 15 a 30 % menos) |
| `assets/` (fuentes, `NOTICES`…), sin recorte | 4,89 MB (**1,69 MB gz**) | igual |
| `assets/` con `trim-web-fonts.js` | 1,58 MB (**0,17 MB gz**) | igual |
| **Descarga de arranque aprox. (gz), sin recorte** | 5,5 a 6,3 MB | 4,96 MB |
| **Descarga de arranque aprox. (gz), con recorte** | 3,95 a 4,8 MB | **3,45 MB** |
| Carpeta `build/web` completa (sin recorte) | 49,4 MB | 54,3 MB (contiene **las dos** versiones; el navegador descarga solo una) |

Otros binarios (compilados, no son web): `flutter build windows --release` 43,5 MB (carpeta `Release`); `flutter build apk --release` **67,4 MB** (APK «gordo» con las tres ABI; `--split-per-abi` lo reduciría y no se aplicó).

- **¿Compila y funciona wasm?** Sí. Se cargó en Chrome 157: Flutter eligió `dart2wasm` + `skwasm` (en modo de un solo hilo, porque la página no está aislada entre orígenes; añadir `Cross-Origin-Embedder-Policy` rompería las imágenes y recursos de otros orígenes y no se hizo). La home y `/ayuda#cuenta` se dibujan correctamente. Los plugins (`printing`, `share_plus`, `flutter_secure_storage`, `shared_preferences`, `web`) permiten el build wasm.
- **Caída a JS:** con `--wasm` el build deja **las dos** versiones y el cargador de Flutter elige en el navegador: los que no soportan WasmGC cargan `main.dart.js` + CanvasKit. Se comprobó cargando el build JS en Chrome. `app_flutter/scripts/netlify-build.sh` usa `--wasm` y, **si el compilador wasm fallara, compila solo JS**.
- **Hallazgo y mejora:** el paquete `lucide_icons_flutter` declara 6 fuentes variables (`LucideVariable-w100..w600.ttf`, **3,3 MB; 1,5 MB gz**) que la app no usa y que Flutter web descarga al arrancar porque figuran en `FontManifest.json`. `app_flutter/scripts/trim-web-fonts.js` las quita del build (`netlify-build.sh` lo ejecuta tras compilar). Efecto: de 4,96 MB a **3,45 MB gz** de descarga de arranque en la ruta wasm (un 30 % menos), sin tocar los iconos (la app usa la familia estática `Lucide`, ya reducida al 3 % por el tree-shaking). Se comprobó en Chrome con el build recortado: los iconos se dibujan igual y el script es repetible (la segunda pasada no quita nada).
- **Cargador de marca** (`web/index.html`): emblema que se dibuja solo, nombre y, pasados 3 s, «Cargando la aplicación…»; solo HTML y CSS, sin dependencias, sigue el tema claro/oscuro del sistema, respeta «reducir movimiento» y se retira con el evento `flutter-first-frame`. Verificado en Chrome en claro y oscuro, con la descarga de la app ralentizada.
- **Tiempos de arranque:** en la prueba con Chrome sin GPU (`swiftshader`) la home tardó ~10 s con wasm y ~10 s con JS hasta el primer dibujo; **no es representativo** (render por software, servidor local). No se midió Lighthouse sobre Netlify: queda para después del despliegue.

## 10. Diferencias deliberadas con React

Recogidas de `app_flutter/README.md` y de F6.

**Generales y F1-F3**

- «Imprimir» de las páginas legales genera un PDF con el mismo contenido (`printing`): en Flutter web la página es un lienzo que `window.print()` no imprime bien.
- El contenido legal está como datos (`features/legal/legal_content.dart`) y no como JSX; los enlaces internos se resuelven con `go_router`. El correo de contacto de Ayuda es texto, no `mailto:`.
- Las fechas de las reservas de experiencias se comparan con el día de Ecuador (React usa el calendario del navegador).
- Los errores de la API se muestran enseguida con «Reintentar» (`retry: null`), como `retry: false` de React Query.
- La hora de una experiencia se escribe como HH:MM (campo de texto con filtro) en vez de `<input type="time">`.

**F4 (administración, ventas y operación)**

- El estado operativo de un vuelo en la lista va en español («Retrasado · est. … · puerta B12»); React muestra el código.
- La fecha y hora (`datetime-local`) son dos campos: fecha DD/MM/AAAA (o calendario) y hora HH:MM de 24 h, siempre en hora de Ecuador.
- Origen y destino de vuelos usan el selector de aeropuertos de la búsqueda (catálogo real) en lugar de un campo de 3 letras con sugerencias.
- El CSV se entrega con `FileSaver`: descarga en web, hoja de compartir en Android y carpeta Descargas en Windows; se antepone la marca BOM UTF-8 para Excel.
- Las migas «Administración › Grupo» solo se ven fuera de compacto.

**F5 (administración, finanzas y sistema)**

- El grafo de la trazabilidad se pinta con `CustomPainter` dentro de un `InteractiveViewer` (pellizco o botones, arrastre); la geometría es `trace_layout.dart`, portada de `trace-layout.ts` **más el enrutado por carriles de §5 (1d)**. Una lista de pasos con el mismo contenido va siempre al lado (debajo en compacto) y cada flecha se anuncia a los lectores de pantalla.
- `RouteLatencyChart` pinta la latencia de las rutas más usadas (React solo la tenía para proveedores, pantalla ya sin enlace), con su tabla alternativa.
- Los contadores «En vivo» no parpadean; el estado se anuncia con texto. Se refrescan cada 3 s (resumen 30 s, webhooks 15 s, flujo y mapa 10 s) y no con la app en segundo plano.
- Las listas son tablas con desplazamiento horizontal en ancho y tarjetas en compacto; los formularios, pantalla completa en compacto.

**De F6 (no existían en React, o mejoran lo que había)**

- Escape cierra los diálogos de administración (§7); el enlace de salto y el orden de Tab existen en Flutter y se prueban.
- El mapa de asientos del checkout no tiene desplazamiento propio (§5, 1a).
- La navegación de la cabecera pasa al menú cuando el texto ampliado no deja sitio (§7).

## 11. Runbook del cambio (NO ejecutado)

Escrito para que lo ejecute una persona con acceso a Netlify, Azure y GitHub. **Nada de esto se hizo en F6.** Cada paso indica cómo comprobarlo.

### Antes de empezar

- [ ] Rama `vuelos` con F0-F6 en verde en CI (jobs `backend`, `frontend`, `flutter`, `flutter-e2e`).
- [ ] Prueba manual en un emulador o teléfono Android y en Windows (`flutter run`) contra la API local: compra de invitado y de cliente, la orden aparece en `/admin/ordenes` y en la trazabilidad, QR y `/verificar/<código>`.
- [ ] Anotar la configuración actual del sitio React en Netlify (para el rollback): raíz `frontend`, build `npm run build`, publicación `dist`, variable `VITE_API_URL`.
- [ ] Decidir el dominio final. **Si el dominio del sitio principal no cambia, no hay que tocar `CORS_ORIGINS` ni `PUBLIC_WEB_URL`** (pasos 3 y 4 se omiten).

### Pasos

1. **Variables y secretos en GitHub** (Settings, Secrets and variables, Actions):
   - Variable `FLUTTER_API_URL` = `https://<fqdn-del-Container-App>/api/v1` (la usan `ci.yml` y `flutter-release.yml`).
   - Secretos de firma del APK: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. Crear el keystore: `keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ram` y `base64 -w0 release.jks`. **Guardar el keystore fuera del repo y con copia de seguridad**: si se pierde, los APK nuevos no se instalan sobre los anteriores. Sin estos secretos el APK se firma con la clave de depuración y el job lo avisa.
   - Comprobar: *Actions* → *Flutter release* → *Run workflow*; descargar el APK y el zip de Windows.
2. **Netlify.** Dos caminos; el **A** conserva el dominio y el historial de despliegues (recomendado):
   - **A. Cambiar el sitio principal.** *Site configuration* → *Build & deploy*: **Base directory** `app_flutter`; **Build command** `bash scripts/netlify-build.sh`; **Publish directory** `app_flutter/build/web`. *Environment variables*: crear `API_URL` = `https://<fqdn>/api/v1` (obligatoria), opcionales `PUBLIC_WEB_URL`, `SHOW_TEST_CARDS` (solo `true` en demos) y `FLUTTER_VERSION`; **no** borrar todavía `VITE_API_URL` (rollback). Antes de publicar, usar un *Deploy preview* de la rama o *Trigger deploy* sin publicar y probar la URL del despliegue.
   - **B. Reapuntar el dominio** desde el segundo sitio (el de Flutter, creado como indica `app_flutter/README.md`) cambiando el dominio personalizado.
   - `app_flutter/web/_redirects` (`/*  /index.html  200`) ya reescribe a la SPA; no hace falta `netlify.toml`.
   - Comprobar en el despliegue: carga con el cargador de marca; `/ayuda#cuenta` baja a la sección; recargar `/verificar/<código>` y `/checkout/<id>` no da 404.
3. **`CORS_ORIGINS` en el Container App** (solo si el origen del front es nuevo). Añadir el origen exacto (`https://<sitio>.netlify.app`, sin barra final) a `CORS_ORIGINS`, separado por comas de los que ya estén, en `deploy/azure/.env.azure` (copia local) y en la Container App: `az containerapp update -g rg-ram-alliance -n vuelos-api --set-env-vars "CORS_ORIGINS=<origen-react>,<origen-flutter>"` (crea una revisión con la misma imagen; `desplegar.sh` **no** sirve aquí, solo cambia la imagen). Android y Windows no envían `Origin` y no lo necesitan. No quitar el origen de React hasta el final. Comprobar: `curl -i -X OPTIONS https://<fqdn>/api/v1/localidades -H "Origin: https://<sitio>" -H "Access-Control-Request-Method: GET"` devuelve `access-control-allow-origin` con ese origen.
4. **`PUBLIC_WEB_URL`** (solo si el dominio final cambia). Mismo `.env.azure` y `az containerapp update --set-env-vars` (no `desplegar.sh`): es el origen que usa el backend en los enlaces de los correos. En el build web, `PUBLIC_WEB_URL` (variable de Netlify) fija el origen del enlace del QR (`/verificar/<código>`); en web, si falta, se usa el origen del navegador; en Android y Windows el QR lleva el código firmado tal cual si no se define. **Los QR ya emitidos apuntan al dominio actual**: no desmontar ese dominio (o dejarlo redirigiendo con 301, conservando la ruta).
5. **Probar contra la API real** en el despliegue de Netlify (compra de invitado completa, inicio de sesión de administrador, un CSV, la trazabilidad con el mapa general). Es la comprobación que el plan pide antes de publicar.
6. **Publicar.** Con el camino A: *Publish deploy* del despliegue de Flutter. Netlify conserva el despliegue anterior de React para el rollback.
7. **Etiquetar y publicar las apps.** Crear la etiqueta `app-v1.0.0` (`git tag app-v1.0.0 && git push origin app-v1.0.0`): `flutter-release.yml` construye el APK, el zip de Windows y el zip web, y crea el Release de GitHub con los tres.
8. **Archivar React.** Una vez estable el sitio nuevo (sugerido: tras una semana sin incidencias):
   1. Etiquetar el último commit que contiene `frontend/`: `git tag react-final <commit> && git push origin react-final` (permite recuperarlo).
   2. **O bien** mover `frontend/` a `legacy/frontend-react/` (`git mv frontend legacy/frontend-react`), **o bien** eliminarlo del árbol (queda en el tag).
   3. Actualizar lo que lo referencia: `tsconfig.json` (`exclude` con `frontend`), `eslint.config.mjs` (`ignores`), `.gitignore` (bloque `/frontend/...`), `docker-compose.microservicios.yml` y `docker/frontend/Dockerfile` (el servicio `frontend` construye `frontend/` con nginx: apuntarlo a `legacy/frontend-react` o sustituirlo por un build web de Flutter), `.claude/launch.json`, y la documentación (`CLAUDE.md`, `README.md`, `frontend/README.md`; esos dos primeros los edita el dueño del repo).
   4. **Job `frontend` de CI** (`.github/workflows/ci.yml`, líneas de `lint`, `test`, `test:pact`, `build` y Playwright): se **elimina** junto con `frontend/`; si se conserva en `legacy/`, cambiar su `working-directory` y marcarlo como no bloqueante. Quitarlo también de los *required status checks* de la rama protegida en GitHub (si no, los PR quedan esperando un job que ya no existe).
   5. **Pact consumidor `vuelos-frontend`:** el consumidor desaparece con `frontend/`. El job `backend` sigue verificando el archivo congelado `contracts/pact/vuelos-frontend-vuelos-api.json` (§8). Decidir entre dejarlo congelado una versión más o retirarlo (archivo, spec del proveedor, script `test:pact:provider`, paso de CI y dependencia, todo junto).
9. **Quitar `VITE_API_URL`** de Netlify y el origen de React de `CORS_ORIGINS` cuando ya no haga falta.

### Rollback

| Qué falló | Cómo volver atrás |
|-----------|-------------------|
| El sitio Flutter falla tras publicar (camino A) | En Netlify, *Deploys*: abrir el último despliegue de React y *Publish deploy*. Es inmediato. |
| El build de Flutter falla en Netlify | No se publica nada: el despliegue anterior sigue activo. Corregir y volver a lanzar. |
| Cambiaste base, build y publicación del sitio | Restaurar los valores anotados (raíz `frontend`, `npm run build`, `dist`, `VITE_API_URL`) y relanzar. |
| Camino B (dominio reapuntado) | Volver a asignar el dominio personalizado al sitio React. |
| CORS: el navegador bloquea las llamadas | Añadir el origen que falte a `CORS_ORIGINS` con `az containerapp update --set-env-vars`. Dejar siempre los dos orígenes (React y Flutter) hasta confirmar. |
| `PUBLIC_WEB_URL` mal puesto | Restaurar el valor anterior en `.env.azure` y en la Container App (`az containerapp update --set-env-vars`); los correos ya enviados no se corrigen. |
| Se archivó `frontend/` y hace falta | `git checkout react-final -- frontend` (o `git revert` del commit de archivado) y restaurar el job `frontend` de CI. |
| APK/Windows con un error grave | Borrar el Release o publicar uno nuevo con otra etiqueta; los artefactos son independientes del sitio. Nunca regenerar el keystore. |

El backend no cambia en ningún paso, así que no hay rollback de datos ni de API.

## 12. Cómo se verificó F6

Desde `app_flutter/`: `dart run build_runner build` (sin diferencias en lo generado), `dart format --output=none --set-exit-if-changed .`, `flutter analyze` (0), `flutter test` (547 pruebas), `flutter test integration_test -d windows` (4 escenarios), `flutter build web --release` y `--wasm`, `flutter build windows --release` y `flutter build apk --release`. Resultados y tamaños en el reporte de la entrega; los de la web, en §9. Comprobaciones manuales en Chrome real: home, `/ayuda#cuenta` (URL con ancla y desplazamiento), cargador en claro y oscuro, carga con wasm y con JS.

## 13. Pendiente y límites

- Prueba en un dispositivo Android real o emulador; Lighthouse sobre el sitio ya publicado; lector de pantalla real.
- Posventa y check-in del cliente (F7, con su propio plan).
- Cobertura `meetsGuideline` para el resto de pantallas de administración.
- `docker-compose.microservicios.yml` sigue construyendo el frontend React hasta que se decida su sustituto.
