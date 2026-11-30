import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/router/guards.dart';
import 'package:ram_alliance_app/core/widgets/public_shell.dart';
import 'package:ram_alliance_app/features/account/login_page.dart';
import 'package:ram_alliance_app/features/admin/admin_shell.dart';
import 'package:ram_alliance_app/features/home/home_page.dart';
import 'package:ram_alliance_app/features/placeholder/not_found_page.dart';
import 'package:ram_alliance_app/features/placeholder/placeholder_page.dart';

GoRoute _todo(String path, String pageName) => GoRoute(
  path: path,
  builder: (context, state) => PlaceholderPage(name: pageName),
);

/// Construye el router con las mismas rutas que `frontend/src/routes/index.tsx`
/// (los QR ya emitidos apuntan a `/verificar/:codigo`).
///
/// Las páginas que aún no se migran muestran [PlaceholderPage] con el nombre
/// de la página de React.
GoRouter buildRouter({
  required Session? Function() readSession,
  required Listenable refresh,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) =>
        appRedirect(session: readSession(), location: state.uri),
    errorBuilder: (context, state) =>
        PublicShell(location: state.uri.path, child: const NotFoundPage()),
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            PublicShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomePage()),
          _todo('/resultados', 'ResultsPage'),
          _todo('/checkout/:offerId', 'CheckoutPage'),
          _todo('/confirmacion/:orderNumber', 'ConfirmationPage'),
          _todo('/recuperar-orden', 'RetrieveOrderPage'),
          _todo('/experiencias', 'ExperiencesPage'),
          _todo('/experiencias/:id', 'ExperienceDetailPage'),
          _todo('/mis-experiencias', 'MyExperiencesPage'),
          GoRoute(
            path: '/login',
            builder: (context, state) =>
                LoginPage(next: state.uri.queryParameters['next']),
          ),
          _todo('/registro', 'RegisterPage'),
          _todo('/verificar-correo', 'VerifyEmailPage'),
          _todo('/mis-ordenes', 'OrderHistoryPage'),
          _todo('/mi-cuenta', 'ProfilePage'),
          _todo('/verificar/:codigo', 'VerifyTicketPage'),
          _todo('/transparencia', 'TransparencyPage'),
          _todo('/condiciones-transporte', 'TransportConditionsPage'),
          _todo('/terminos', 'TermsPage'),
          _todo('/privacidad', 'PrivacyPage'),
          _todo('/ayuda', 'HelpPage'),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          _todo('/admin/dashboard', 'AdminDashboardPage'),
          _todo('/admin/ordenes', 'AdminOrdersPage'),
          _todo('/admin/reservas', 'AdminReservationsPage'),
          _todo('/admin/vuelos', 'AdminFlightsPage'),
          _todo('/admin/aeropuertos', 'AdminAirportsPage'),
          _todo('/admin/usuarios', 'AdminUsersPage'),
          _todo('/admin/facturacion', 'AdminInvoicesPage'),
          _todo('/admin/facturacion-booking', 'AdminBookingBillingPage'),
          _todo('/admin/auditoria', 'AdminAuditPage'),
          _todo('/admin/webhooks', 'AdminWebhooksPage'),
          _todo('/admin/observabilidad', 'AdminObservabilityPage'),
        ],
      ),
    ],
  );
}

/// Router de la app, atado a la sesión: al iniciar o cerrar sesión se vuelven
/// a evaluar las guardas.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(sessionProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);
  final router = buildRouter(
    readSession: () => ref.read(sessionProvider).session,
    refresh: refresh,
  );
  ref.onDispose(router.dispose);
  return router;
});
