# RAM Alliance · app Flutter (web, Android, Windows)

Reemplazo del frontend React (`../frontend/`) por **una sola app Flutter** para web, Android y Windows. Consume el mismo backend NestJS REST `/api/v1`; el backend, la base de datos y los contratos no cambian. Plan y fases: `docs/planes/2026-11-30-migracion-frontend-flutter.md`.

**Estado: F0-F6 hechas (F6: endurecimiento y preparación del cambio).** El cambio del sitio principal y el archivo de React **no se han ejecutado**: el runbook está en `docs/RDA3/MIGRACION-FLUTTER.md`. Antes de F6 estaban hechas, además de F0 (núcleo, router de 31 rutas, tema, kit de UI) y F1 (búsqueda, checkout, confirmación, recuperar orden, verificar billete) están hechas:

- **F2 cuenta:** `/login` (con `?next=`, redirige a `/admin` o `/mis-ordenes` según el rol), `/registro` (reglas de `registration-schema.ts` portadas; tras crear la cuenta inicia sesión y agrega a ella el viaje que se compró como invitado), `/verificar-correo`, `/mis-ordenes` (historial con cursor y «Cargar más viajes», agregar un viaje de invitado), `/mi-cuenta` (perfil y preferencia de ofertas). La cabecera cambia por tipo de sesión (invitado, cliente, administrador), en ancho y en el menú compacto.
- **F3 experiencias y contenido:** `/experiencias` (búsqueda con espera de 350 ms, paginación de 12), `/experiencias/:id` (reserva con `Idempotency-Key` y pago simulado), `/mis-experiencias` (con cancelación; sin sesión no redirige: la página invita a iniciar sesión, como React), `/transparencia`, `/condiciones-transporte`, `/terminos`, `/privacidad`, `/ayuda` (anclas `#cuenta`, `#familias`…) y el 404 con el diseño de React.

- **F4 admin I (ventas y operación):** `/admin/dashboard` (KPIs, gráficas pintadas con `CustomPainter` con los colores del tema, ventana 7/30/90 días, refresco cada 60 s), `/admin/ordenes` (filtros, «Cargar más» por cursor, detalle con pasajeros, QR y asientos), `/admin/reservas` (mostrador: filtros, detalle, check-in, cotización y cancelación con `Idempotency-Key`, exportación CSV), `/admin/vuelos` (crear con sugerencias, editar, reprogramar, estado/puerta/retraso, cancelar, eliminar con `409 FLIGHT_IN_USE`, cabina y asientos reservados) y `/admin/aeropuertos` (alta con confirmación y `confirmar: true`). 
- **F5 admin II (finanzas y sistema):** `/admin/facturacion` (facturas con filtros y detalle de líneas, IVA y totales), `/admin/facturacion-booking` (conciliación: totales, resumen por día de Ecuador, alertas de IVA, notas de crédito, CSV), `/admin/usuarios` (alta, roles, `409 LAST_ADMIN` explicado, aviso de que el rol aplica al próximo inicio de sesión), `/admin/auditoria` (trazabilidad: línea de tiempo con filtros y cursor `antes`, pasos de saga, CSV, flujo y mapa general), `/admin/webhooks` (suscripciones y entregas, reintento, `?estado=DEAD`) y `/admin/observabilidad` (resumen de la base de datos y «En vivo» del proceso). Ya no queda ninguna ruta «En migración»; `AdminProvidersPage` y `AdminNodesHealthPage` no se migran (React las redirige al dashboard). React sigue en producción hasta alcanzar la paridad.

**F6 endurecimiento (resumen; detalle y cifras en `MIGRACION-FLUTTER.md`):**

- **Defectos corregidos:** el mapa de asientos ya no atrapa la rueda (crece a su alto natural); `/ayuda#cuenta` y `/transparencia#familias` conservan el `#` y se desplazan a la sección (`core/router/url_strategy*.dart`); `→` y `≥` se dibujan sin red (fuente de respaldo `SymbolsFallback`, ver «Fuente»); en la trazabilidad las aristas entre nodos no contiguos rodean por un carril lateral (`trace_layout.dart`) y «Ver flujo» está junto a los filtros y en la primera columna de la tabla.
- **Accesibilidad:** objetivos táctiles de 48 px en compacto (`context.minTouch`), texto al 130 % sin desbordes, enlace «Saltar al contenido» (`SkipLink`) y orden de Tab cabecera-contenido-pie, Escape cierra los diálogos de administración. Pruebas en `test/accessibility/` (guías `meetsGuideline`, 1,3× y teclado) y `test/core/contrast_test.dart` (AA de los tokens, claro y oscuro).
- **Web:** `netlify-build.sh` compila con `--wasm` (con caída a JS), quita las fuentes variables de Lucide que no se usan (`scripts/trim-web-fonts.js`) y `web/index.html` trae un cargador de marca sin dependencias.
- **e2e:** `integration_test/` (3 escenarios de Playwright portados, 4 pruebas) sobre la app real de Windows con la API simulada (`test/support/e2e_api.dart`); job `flutter-e2e` en CI.
- **Contrato:** `test/contract/api_contract_test.dart` comprueba que cada operación de `lib/core/api/api_endpoints.dart` (la lista de lo que consume la app, que a su vez debe coincidir con lo que llaman los repositorios) existe en `contracts/vuelos-ecommerce-openapi.yaml`. Es la contrapartida del Pact de React, que se mantiene hasta el cambio.

**Diferencias con React en F5:**

- El grafo de la trazabilidad (`features/admin/presentation/audit/trace_flow_graph.dart`) se pinta con `CustomPainter` dentro de un `InteractiveViewer` (pellizco o botones para acercar, arrastre). La geometría es `trace_layout.dart`, portada tal cual de `trace-layout.ts`. La lista de pasos con el mismo contenido va siempre al lado (debajo en compacto) y cada flecha se anuncia a los lectores de pantalla; tocar una flecha o un paso muestra su detalle.
- `LatencyChart.tsx` dibuja el historial de un proveedor (pantalla que React ya no enlaza): aquí `RouteLatencyChart` pinta con `CustomPainter` la latencia (promedio y máximo) de las rutas más usadas, con su tabla alternativa.
- Los contadores «En vivo» no parpadean al cambiar; el estado se anuncia con texto («En vivo · actualizado…», «En pausa», «Sin conexión»). Se refrescan cada 3 s (resumen 30 s, webhooks 15 s, flujo y mapa 10 s) y no con la app en segundo plano. Los contadores de proceso se reinician con el servidor, como avisa la pantalla.
- Los CSV (conciliación y trazabilidad) usan `FileSaver` igual que el de reservas.
- Las listas son tablas con desplazamiento horizontal en ancho y tarjetas en compacto; los formularios, pantalla completa en compacto.


**Admin adaptable:** en ancho (≥ 600) las listas son tablas que se desplazan en horizontal si no caben; en compacto (< 600, Android) son tarjetas. Los formularios y detalles son diálogos centrados en ancho y pantalla completa (con las acciones fijas abajo) en compacto; las confirmaciones son diálogo u hoja inferior (`features/admin/presentation/widgets/`).

**Diferencias con React en F4:**

- El estado operativo de un vuelo en la lista va en español («Retrasado · est. … · puerta B12»); React muestra el código.
- La fecha y hora (`datetime-local`) son dos campos: fecha DD/MM/AAAA (o calendario) y hora HH:MM de 24 h, siempre en hora de Ecuador (`RamDateTimeField`).
- Origen y destino de vuelos usan el selector de aeropuertos de la búsqueda (catálogo real) en lugar de un campo de 3 letras con sugerencias.
- El CSV de reservas se entrega con `core/files/save_file.dart`: descarga en web, hoja de compartir en Android (`share_plus`) y carpeta Descargas en Windows (`path_provider`). Se antepone la marca BOM UTF-8 para Excel. Es reutilizable (`FileSaver.saveText`).
- Las migas «Administración › Grupo» solo se ven fuera de compacto.

**Diferencias con React (decididas):**

- «Imprimir» de las páginas legales genera un PDF con el mismo contenido (`legal_pdf.dart`, paquete `printing`), porque en Flutter web la página es un lienzo que `window.print()` no imprime bien.
- El contenido legal está como datos (`features/legal/legal_content.dart`) y no como JSX; los enlaces internos se resuelven con `go_router`. El correo de contacto de Ayuda es texto, no `mailto:`.
- Las fechas de las reservas de experiencias se comparan con el día de Ecuador (React usa el calendario del navegador).
- Los errores de la API se muestran enseguida con «Reintentar»: `ProviderScope(retry: null)` equivale a `retry: false` de React Query (Riverpod 3 reintenta por defecto).
- La hora de una experiencia se escribe como HH:MM (campo de texto con filtro) en vez de `<input type="time">`.

## Requisitos

- Flutter 3.50.1 (Dart 3.14). En esta máquina: `C:\src\flutter\bin`.
- Web: Chrome. Android: Android Studio con cmdline-tools y un emulador. Windows: Visual Studio con «Desarrollo para el escritorio con C++».
- API local: `npm run start:dev` en la raíz del repo (puerto 3000) y `npm run seed:vuelos`.

## Cómo correr

```bash
cd app_flutter
flutter pub get

# Web (puerto 5180 para no chocar con el Vite de frontend/ en 5173)
flutter run -d chrome --web-port 5180

# Windows
flutter run -d windows

# Android (emulador): el host se ve en 10.0.2.2, no en localhost
flutter run -d emulator-5554 --dart-define=API_URL=http://10.0.2.2:3000/api/v1
```

En desarrollo no hace falta tocar `CORS_ORIGINS`: fuera de producción la API acepta cualquier origen `http://localhost:<puerto>` (`src/main.ts`). Solo el sitio publicado (Netlify) necesita estar en `CORS_ORIGINS` del Container App.

### Variables de compilación (`--dart-define`)

| Variable | Por defecto | Uso |
|----------|-------------|-----|
| `API_URL` | `http://localhost:3000/api/v1` | Base de la API. Un valor vacío cuenta como no definido. Emulador Android: `http://10.0.2.2:3000/api/v1`. |
| `SHOW_TEST_CARDS` | `false` | Muestra las tarjetas de prueba del pago simulado (F1). |
| `PUBLIC_WEB_URL` | vacío | Origen público del sitio, para el enlace del QR (`/verificar/<código>`). En web, si falta, se usa el origen del navegador; en Android/Windows sin él el QR lleva el código firmado tal cual. |

El `http` en claro solo funciona en builds **debug** de Android (`android/app/src/debug/.../network_security_config.xml`, solo `10.0.2.2`, `10.0.3.2`, `localhost`, `127.0.0.1`); release exige https.

## Verificación

```bash
dart run build_runner build --delete-conflicting-outputs   # freezed + json_serializable
dart format .                                              # CI usa --set-exit-if-changed
flutter analyze                                            # very_good_analysis, 0 issues
flutter test                                               # unitarias, widgets, accesibilidad, contrato, e2e en la VM
flutter test integration_test -d windows                   # e2e sobre la app real de Windows (API simulada)
flutter build web --release --wasm                         # wasm + JS; el navegador elige
```

- `test/accessibility/`: guías `meetsGuideline` (tamaño táctil, etiquetas, contraste), texto 1,3× y teclado en las pantallas clave.
- `test/contract/`: las rutas que usa la app existen en el OpenAPI (`../contracts/vuelos-ecommerce-openapi.yaml`, generado; no se edita).
- `test/features/e2e_scenarios_test.dart` e `integration_test/app_e2e_test.dart` corren los mismos escenarios (`test/support/e2e_scenarios.dart`) en la VM y en Windows.
- Si añades una llamada a la API en un repositorio, regístrala en `lib/core/api/api_endpoints.dart` o el test de contrato falla.

Android y Windows se compilan en CI (`.github/workflows/flutter-release.yml`); `ci.yml` corre `flutter` (formato, análisis, pruebas, build web wasm) y `flutter-e2e` (Windows).

## Generación de código

- **Modelos** (`lib/core/api/models/*.dart`): `freezed` + `json_serializable`. Los `*.freezed.dart` y `*.g.dart` **se versionan**; el job `flutter` de CI regenera y falla si hay diferencias (`git diff --exit-code`).
- **Cliente de la API**: ver la decisión siguiente.

### Decisión: cliente de la API escrito a mano en F0

`swagger_parser` (2.4.0) está configurado en `swagger_parser.yaml` (Retrofit + Freezed, salida en `lib/core/api/generated/`), pero **no se pudo usar** con `contracts/vuelos-ecommerce-openapi.yaml`: su validación rechaza el documento por parámetros duplicados (`Idempotency-Key` y `X-Device-Fingerprint` aparecen dos veces en varias operaciones) y avisa de parámetros de ruta sin `required: true`. El contrato se genera desde Nest y no se edita a mano, así que la corrección debe hacerse en los decoradores de Swagger del backend (fuera del alcance de F0).

Por ahora hay repositorios mínimos a mano (`lib/core/api/data/`: `auth/login`, `auth/invitado`, `localidades`) sobre `ApiClient`, y modelos `freezed` para sus respuestas. Cuando el contrato valide, `dart run swagger_parser` + `build_runner` generará el resto y se irán sustituyendo (el plan ya prevé repositorios a mano donde el esquema sea pobre). `lib/core/api/generated/` está excluido del análisis.

## Estructura

```
lib/
  main.dart            arranque: zona horaria, token guardado, preferencias
  app.dart             MaterialApp.router, tema y locale es_EC
  core/
    config/            AppConfig (--dart-define)
    api/               ApiClient (dio + interceptores), ProblemDetails, wake-up, data/, models/
    auth/              Session (JWT sin verificar), SessionController, TokenStore (web: sessionStorage; Android/Windows: secure storage)
    router/            go_router, guardas (appRedirect), las 31 rutas
    theme/             tokens RAM claro/oscuro, ThemeData, logo, selector de tema
    money/             Money en unidades menores enteras
    time/              America/Guayaquil, formateo es_EC
    widgets/           kit de UI: botón, campo, tarjeta, insignia, estados, shells adaptables
  features/            home, account, admin (shell, menú y las páginas de F4 y F5)
  core/files/          save_file.dart: guardar/compartir archivos (import condicional web/io)
test/                  money, tiempo, sesión, ApiClient/ProblemDetails, guardas, fuente, contraste, contrato, accesibilidad, widgets y flujos
web/                   index.html, _redirects (SPA), favicon
assets/fonts/          Instrument Sans (variable) + SymbolsFallback (DejaVu) y sus licencias
scripts/               netlify-build.sh, trim-web-fonts.js
integration_test/      e2e sobre la app real (Windows)
```

Dentro de cada feature, cuando crezca: `data/` (repositorios), `application/` (providers) y `presentation/` (pantallas).

### Convenciones

- Se importa `package:material_ui/material_ui.dart` (Material en Flutter 3.50), no `flutter/material.dart`.
- Dinero: `Money` en unidades menores enteras; el string decimal de la API se convierte al entrar. Nunca `double`.
- Tiempo: instantes en UTC; la interfaz muestra y escribe hora de Ecuador (`core/time`).
- Errores: todo fallo de red o de la API llega como `ProblemDetails` (el `detail` en inglés del backend no se muestra; sí `message` en español y el `correlationId`).
- Las páginas devuelven un widget de alto natural; el shell (`PublicShell`/`AdminShell`) aporta el scroll.
- Puntos de corte: compacto < 600, medio 600-1024, ancho > 1024 (`ScreenSize`). El admin usa cajón en compacto, riel de iconos en medio y barra lateral en ancho.

### Fuente

Instrument Sans va empaquetada (`assets/fonts/InstrumentSans-Variable.ttf`, licencia SIL OFL), sin pedir nada por red. Fontsource solo trae `woff2` (que Flutter no carga en Android/Windows), así que se convirtió una vez a TTF con `fontTools` (subconjunto latino, eje `wght` 400-700; basta para español). Los pesos se piden con `FontVariation('wght', n)` desde `ramStyle()` en `core/theme/app_theme.dart`.

**Símbolos de respaldo (F6).** Instrument Sans no trae `→` ni `≥` (ni `✓`, `≤`…), que la app usa en rutas y flujos: sin respaldo saldrían como cuadros en Android y Windows sin red. `assets/fonts/SymbolsFallback-Regular.ttf` (4 KB) es un subconjunto de **DejaVu Sans** (licencia libre, `assets/fonts/DejaVu-LICENSE.txt`) y va en `fontFamilyFallback` de todos los estilos. `test/core/font_coverage_test.dart` recorre todo carácter no ASCII de `lib/` y falla si ninguna de las dos fuentes lo dibuja. Para añadir un símbolo nuevo: `python -m fontTools.subset DejaVuSans.ttf --unicodes=U+… --output-file=assets/fonts/SymbolsFallback-Regular.ttf` incluyendo los que ya están (ver la lista en el test).

## Despliegue web en Netlify (segundo sitio)

El sitio de React sigue como está; Flutter va en un **segundo sitio** hasta el cambio. El paso a sitio principal (con rollback) está en el runbook de `docs/RDA3/MIGRACION-FLUTTER.md`; **no se ha ejecutado**.

1. Netlify → *Add new site* → importar este repo, rama `vuelos`.
2. **Base directory:** `app_flutter`.
3. **Build command:** `bash scripts/netlify-build.sh` (instala Flutter porque la imagen de Netlify no lo trae y ejecuta `flutter build web --release --wasm --dart-define=API_URL=...`; si el build wasm fallara compila solo JS, y después quita las fuentes variables de Lucide que no se usan con `scripts/trim-web-fonts.js`).
4. **Publish directory:** `app_flutter/build/web`.
5. Variables del sitio: `API_URL=https://<fqdn>/api/v1` (obligatoria), opcionales `FLUTTER_VERSION`, `PUBLIC_WEB_URL`, `SHOW_TEST_CARDS`.
6. `web/_redirects` (`/*  /index.html  200`) ya hace de SPA: las URLs sin `#` (`/verificar/:codigo`, `/checkout/:offerId`) funcionan al recargar.
7. **CORS:** añade el origen del nuevo sitio (`https://<sitio>.netlify.app`) a `CORS_ORIGINS` del Container App con `az containerapp update -g rg-ram-alliance -n vuelos-api --set-env-vars "CORS_ORIGINS=<origen-react>,<origen-nuevo>"` (`desplegar.sh` solo cambia la imagen). Hecho el 2026-11-30 para `https://ram-alliance-flutter.netlify.app`.
8. **Acceso:** si Netlify crea el sitio con *Team protection* (privado), desactívala en *Site configuration → Access & security → Visitor access* para que sea público. Android y Windows no envían `Origin`: no lo necesitan.

## CI y distribución

- `.github/workflows/ci.yml`, job `flutter`: `pub get`, `dart format --set-exit-if-changed`, `build_runner` + `git diff --exit-code`, `flutter analyze`, `flutter test`, `flutter build web --release --wasm`. Job `flutter-e2e` (`windows-latest`): `flutter test integration_test -d windows`.
- `.github/workflows/flutter-release.yml`: en push a `vuelos` con cambios en `app_flutter/**` y en tags `app-v*` construye el APK (Android), el zip de Windows y el zip web, y los sube como artefactos; con tag `app-v*` crea además un Release con los tres.
  - Variable de repositorio `FLUTTER_API_URL` = URL de la API que se compila dentro de los binarios.
  - Firma del APK: secretos `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. Sin ellos se firma con la clave debug y el job lo avisa. Si se pierde el keystore, los APK nuevos no se instalan sobre los anteriores. `android/app/build.gradle.kts` lee `android/key.properties` si existe (ignorado por git, igual que `*.jks`).
  - Crear el keystore: `keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ram` y `base64 -w0 release.jks` para el secreto.

## Resiliencia y trazas (RDA3)

- `lib/core/api/request_resilience.dart`: hasta 2 reintentos automáticos para GET/HEAD y peticiones con `Idempotency-Key` (la misma clave en cada intento) ante red, 502/503/504/429 o 409 en curso; el botón de pago muestra «Reintentando el pago (intento n)…».
- Un 401 durante la compra no cierra la sesión ni marca la compra como fallida: ofrece recuperar la orden (`classifyPurchaseError` en `checkout_logic.dart`).
- `--dart-define=SEND_TRACEPARENT=true` (solo web) envía `traceparent` para ver la compra como una sola traza en Jaeger; siempre se envía `X-Correlation-Id`.
- Pruebas: `test/core/api_resilience_test.dart` y los escenarios e2e de `integration_test/`. Evidencia: [docs/RDA3](../docs/RDA3/README.md).

## Pendiente (siguientes fases)

- **El cambio** (sitio principal a Flutter, archivo de `frontend/`, decisión sobre el Pact): runbook en `MIGRACION-FLUTTER.md`; lo ejecuta una persona con acceso a Netlify, Azure y GitHub.
- Prueba en un dispositivo o emulador Android reales; Lighthouse sobre el sitio publicado; lector de pantalla real.
- F7 (opcional): posventa y check-in del cliente, con su propio plan.
