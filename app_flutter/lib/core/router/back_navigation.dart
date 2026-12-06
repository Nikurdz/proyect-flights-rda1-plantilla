import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';

/// Atrás de Android.
///
/// Toda la navegación usa `context.go`, así que el `Navigator` solo tiene una
/// página y el botón atrás cerraría la app. En vez de cambiar `go` por `push`
/// (rompería las URL de la web y los QR), la app lleva su propio historial de
/// ubicaciones y lo recorre hacia atrás. Solo actúa fuera de la web: allí el
/// navegador ya tiene su botón atrás.

/// Las ubicaciones por las que pasó la persona, de la más antigua a la actual.
class NavigationHistory {
  static const _maxEntries = 50;

  final List<String> _stack = [];

  List<String> get entries => List.unmodifiable(_stack);

  String? get current => _stack.isEmpty ? null : _stack.last;

  /// Anota que el router llegó a [uri].
  void record(Uri uri) {
    final location = uri.toString();
    if (location.isEmpty) return;
    final top = _stack.isEmpty ? null : _stack.last;
    if (top == location) return;

    // Volver a un lugar donde ya se estuvo (el logo, «Volver a resultados»)
    // recorta el historial hasta allí, como lo haría el navegador.
    final seen = _stack.lastIndexOf(location);
    if (seen >= 0) {
      _stack.removeRange(seen + 1, _stack.length);
      return;
    }

    // Cambiar solo los filtros (resultados, auditoría) no crea otra pantalla.
    if (top != null && Uri.parse(top).path == uri.path) {
      _stack[_stack.length - 1] = location;
      return;
    }

    // Tras iniciar sesión, el destino ocupa el lugar de `/login?next=…`.
    if (top != null) {
      final topUri = Uri.parse(top);
      final next = topUri.queryParameters['next'];
      if (topUri.path == '/login' &&
          next != null &&
          (next == location || Uri.tryParse(next)?.path == uri.path)) {
        _stack[_stack.length - 1] = location;
        return;
      }
    }

    // Una compra pagada no se puede volver a recorrer hacia atrás.
    if (uri.path.startsWith('/confirmacion/')) {
      final hasHome = _stack.contains('/');
      _stack
        ..clear()
        ..addAll([if (hasHome) '/', location]);
      return;
    }

    _stack.add(location);
    if (_stack.length > _maxEntries) {
      _stack.removeRange(0, _stack.length - _maxEntries);
    }
  }

  /// Quita [current] y devuelve a dónde volver (`null` si no hay a dónde).
  String? back(String current) {
    if (_stack.isNotEmpty && _stack.last == current) _stack.removeLast();
    return _stack.isEmpty ? null : _stack.last;
  }
}

/// La salida del checkout (pregunta «¿Salir de la compra?» mientras haya
/// cupo retenido). La registra `CheckoutPage` mientras está en pantalla.
class CheckoutLeaveRegistry {
  Future<void> Function()? handler;
}

final checkoutLeaveRegistryProvider = Provider<CheckoutLeaveRegistry>(
  (ref) => CheckoutLeaveRegistry(),
);

/// Navegadores de las dos `ShellRoute`, para saber si hay un menú o un diálogo
/// abierto dentro de ellos.
final shellNavigatorKeys = Expando<List<GlobalKey<NavigatorState>>>(
  'shellNavigatorKeys',
);

/// Historial de la app, alimentado por el router. Fuera de la web.
final navigationHistoryProvider = Provider<NavigationHistory>((ref) {
  final history = NavigationHistory();
  if (kIsWeb) return history;
  final router = ref.watch(routerProvider);
  void listener() {
    final config = router.routerDelegate.currentConfiguration;
    if (config.isNotEmpty) history.record(config.uri);
  }

  router.routerDelegate.addListener(listener);
  ref.onDispose(() => router.routerDelegate.removeListener(listener));
  listener();
  return history;
});

String _locationOf(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

bool _hasImperativeRoute(GoRouter router) {
  if (router.routerDelegate.navigatorKey.currentState?.canPop() ?? false) {
    return true;
  }
  for (final key
      in shellNavigatorKeys[router] ?? const <GlobalKey<NavigatorState>>[]) {
    if (key.currentState?.canPop() ?? false) return true;
  }
  return false;
}

/// Atiende el botón atrás del sistema. Devuelve `true` si lo resolvió la app y
/// `false` si debe seguir Flutter (cerrar un diálogo o el menú, o salir).
bool handleSystemBack({
  required GoRouter router,
  required NavigationHistory history,
  required CheckoutLeaveRegistry leave,
}) {
  // Un diálogo, el menú lateral o una lista desplegada se cierran primero.
  if (_hasImperativeRoute(router)) return false;

  final current = _locationOf(router);
  final path = Uri.parse(current).path;

  if (path.startsWith('/checkout/')) {
    final leaveCheckout = leave.handler;
    if (leaveCheckout != null) {
      unawaited(leaveCheckout());
      return true;
    }
  }

  final previous = history.back(current);
  if (previous != null && previous != current) {
    router.go(previous);
    return true;
  }

  if (path.startsWith('/admin') && path != '/admin/dashboard') {
    router.go('/admin/dashboard');
    return true;
  }
  if (path != '/') {
    router.go('/');
    return true;
  }
  return false;
}

/// Instala el atrás de Android por encima del despachador del router.
///
/// Va en `MaterialApp.router(builder: …)`, que envuelve al `Router`: un
/// `BackButtonListener` ahí no encuentra ningún `Router` por encima. Un
/// observador del binding sí funciona, y como se registra antes de que el
/// `Router` pida el atrás, recibe el aviso primero.
class BackNavigationScope extends ConsumerStatefulWidget {
  const BackNavigationScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BackNavigationScope> createState() =>
      _BackNavigationScopeState();
}

class _BackNavigationScopeState extends ConsumerState<BackNavigationScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async => handleSystemBack(
    router: ref.read(routerProvider),
    history: ref.read(navigationHistoryProvider),
    leave: ref.read(checkoutLeaveRegistryProvider),
  );

  @override
  Widget build(BuildContext context) {
    // Crear el historial desde el principio: así anota la primera ruta.
    ref.watch(navigationHistoryProvider);
    return widget.child;
  }
}
