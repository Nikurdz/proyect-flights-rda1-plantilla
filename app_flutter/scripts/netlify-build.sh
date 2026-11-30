#!/usr/bin/env bash
# Build de la app Flutter web en Netlify (la imagen de build no trae Flutter).
#
# Configuración del sitio en Netlify:
#   Base directory:    app_flutter
#   Build command:     bash scripts/netlify-build.sh
#   Publish directory: app_flutter/build/web
#
# El build es `--wasm` con caída a JS (ver abajo; cifras en
# src/modules/vuelos/docs/RDA3-docs/MIGRACION-FLUTTER.md).
#
# Variables de entorno del sitio:
#   API_URL           (obligatoria) https://<fqdn>/api/v1
#   FLUTTER_VERSION   (opcional)    por defecto 3.50.1
#   PUBLIC_WEB_URL    (opcional)    origen público del sitio, para enlaces
#   SHOW_TEST_CARDS   (opcional)    "true" para mostrar las tarjetas de prueba
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
FLUTTER_DIR="${HOME}/flutter-sdk"

if [ -z "${API_URL:-}" ]; then
  echo "Falta API_URL (https://<fqdn>/api/v1) en las variables del sitio de Netlify." >&2
  exit 1
fi

# Netlify conserva ~/ entre builds si hay caché; si no, se descarga.
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "Instalando Flutter ${FLUTTER_VERSION}..."
  rm -rf "${FLUTTER_DIR}"
  curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" -o /tmp/flutter.tar.xz
  mkdir -p "${FLUTTER_DIR}.tmp"
  tar -xf /tmp/flutter.tar.xz -C "${FLUTTER_DIR}.tmp"
  mv "${FLUTTER_DIR}.tmp/flutter" "${FLUTTER_DIR}"
  rm -rf "${FLUTTER_DIR}.tmp" /tmp/flutter.tar.xz
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"
export FLUTTER_SUPPRESS_ANALYTICS=true
# Netlify corre como root y el repo puede pertenecer a otro usuario.
git config --global --add safe.directory "${FLUTTER_DIR}" || true

flutter --version
flutter config --no-analytics >/dev/null 2>&1 || true
flutter pub get

DEFINES=(--dart-define="API_URL=${API_URL}")
[ -n "${PUBLIC_WEB_URL:-}" ] && DEFINES+=(--dart-define="PUBLIC_WEB_URL=${PUBLIC_WEB_URL}")
[ -n "${SHOW_TEST_CARDS:-}" ] && DEFINES+=(--dart-define="SHOW_TEST_CARDS=${SHOW_TEST_CARDS}")

# Mejor opción primero: WebAssembly (skwasm). Genera además la versión JS
# (CanvasKit) y el cargador elige en el navegador: Chrome/Edge/Firefox recientes
# usan wasm, los demás caen solos a JS. Si el compilador a wasm fallara, se
# compila solo la versión JS: el sitio sale igual.
if flutter build web --release --wasm "${DEFINES[@]}"; then
  echo "Build web: wasm + JS (el navegador elige)"
else
  echo "El build wasm falló; se compila solo JS." >&2
  flutter build web --release "${DEFINES[@]}"
fi
# Quita las fuentes variables de Lucide que la app no usa (~1,5 MB comprimidas).
node scripts/trim-web-fonts.js build/web
echo "Listo: build/web"
