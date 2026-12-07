import 'dart:ui_web' as ui_web;

import 'package:flutter_web_plugins/url_strategy.dart';

/// URLs sin «#» (`/verificar/:codigo`, `/checkout/:offerId`) y **conservando el
/// fragmento**: con la estrategia por defecto `/ayuda#cuenta` perdía el `#` y
/// la página no se desplazaba a la sección. `includeHash` deja el fragmento en
/// la ruta que ve `go_router` (`state.uri.fragment`).
void configureUrlStrategy() {
  // El analizador resuelve `flutter_web_plugins` con su variante no web (otro
  // `PlatformLocation`); al compilar para web el tipo es el de `dart:ui_web`.
  setUrlStrategy(
    // ignore: argument_type_not_assignable, prefer_const_constructors
    PathUrlStrategy(const ui_web.BrowserPlatformLocation(), true),
  );
}
