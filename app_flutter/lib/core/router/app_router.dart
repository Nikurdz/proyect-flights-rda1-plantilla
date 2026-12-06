import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/router/back_navigation.dart';
import 'package:ram_alliance_app/core/router/guards.dart';
import 'package:ram_alliance_app/core/widgets/public_shell.dart';
import 'package:ram_alliance_app/features/account/login_page.dart';
import 'package:ram_alliance_app/features/account/presentation/order_history_page.dart';
import 'package:ram_alliance_app/features/account/presentation/profile_page.dart';
import 'package:ram_alliance_app/features/account/presentation/register_page.dart';
import 'package:ram_alliance_app/features/account/presentation/verify_email_page.dart';
import 'package:ram_alliance_app/features/admin/admin_shell.dart';
import 'package:ram_alliance_app/features/admin/presentation/airports/admin_airports_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/audit/admin_audit_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/dashboard/admin_dashboard_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/flights/admin_flights_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/invoices/admin_booking_billing_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/invoices/admin_invoices_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/observability/admin_observability_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/orders/admin_orders_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/reservations/admin_reservations_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/users/admin_users_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/webhooks/admin_webhooks_page.dart';
import 'package:ram_alliance_app/features/checkout/presentation/checkout_page.dart';
import 'package:ram_alliance_app/features/experiences/presentation/experience_detail_page.dart';
import 'package:ram_alliance_app/features/experiences/presentation/experiences_page.dart';
import 'package:ram_alliance_app/features/experiences/presentation/my_experiences_page.dart';
import 'package:ram_alliance_app/features/home/home_page.dart';
import 'package:ram_alliance_app/features/legal/legal_content.dart';
import 'package:ram_alliance_app/features/legal/legal_page.dart';
import 'package:ram_alliance_app/features/orders/presentation/confirmation_page.dart';
import 'package:ram_alliance_app/features/orders/presentation/retrieve_order_page.dart';
import 'package:ram_alliance_app/features/orders/presentation/verify_ticket_page.dart';
import 'package:ram_alliance_app/features/placeholder/not_found_page.dart';
import 'package:ram_alliance_app/features/results/presentation/results_page.dart';

/// Una ruta sin animación de transición. Las páginas devuelven un alto
/// natural dentro del `Navigator` del shell, y mientras dos páginas conviven
/// (al cambiar de ruta con una transición) el `Overlay` da a ambas las medidas
/// de una sola: la más alta se desbordaba. Sin transición no conviven.
GoRoute _page(
  String path,
  Widget Function(BuildContext context, GoRouterState state) build,
) => GoRoute(
  path: path,
  pageBuilder: (context, state) =>
      NoTransitionPage<void>(key: state.pageKey, child: build(context, state)),
);

/// Construye el router con las mismas rutas que `frontend/src/routes/index.tsx`
/// (los QR ya emitidos apuntan a `/verificar/:codigo`).
///
/// Desde F5 todas las páginas están migradas: no queda ninguna ruta de
/// relleno.
GoRouter buildRouter({
  required Session? Function() readSession,
  required Listenable refresh,
  String initialLocation = '/',
}) {
  final publicNavigator = GlobalKey<NavigatorState>(debugLabel: 'public-shell');
  final adminNavigator = GlobalKey<NavigatorState>(debugLabel: 'admin-shell');
  final router = GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) =>
        appRedirect(session: readSession(), location: state.uri),
    errorBuilder: (context, state) =>
        PublicShell(location: state.uri.path, child: const NotFoundPage()),
    routes: [
      ShellRoute(
        navigatorKey: publicNavigator,
        builder: (context, state, child) =>
            PublicShell(location: state.uri.path, child: child),
        routes: [
          _page(
            '/',
            (context, state) => HomePage(query: state.uri.queryParameters),
          ),
          _page(
            '/resultados',
            (context, state) => ResultsPage(query: state.uri.queryParameters),
          ),
          _page(
            '/checkout/:offerId',
            (context, state) =>
                CheckoutPage(offerId: state.pathParameters['offerId']!),
          ),
          _page(
            '/confirmacion/:orderNumber',
            (context, state) => ConfirmationPage(
              orderNumber: state.pathParameters['orderNumber']!,
            ),
          ),
          _page(
            '/recuperar-orden',
            (context, state) => const RetrieveOrderPage(),
          ),
          _page('/experiencias', (context, state) => const ExperiencesPage()),
          _page(
            '/experiencias/:id',
            (context, state) =>
                ExperienceDetailPage(id: state.pathParameters['id']!),
          ),
          _page(
            '/mis-experiencias',
            (context, state) => const MyExperiencesPage(),
          ),
          _page(
            '/login',
            (context, state) =>
                LoginPage(next: state.uri.queryParameters['next']),
          ),
          _page(
            '/registro',
            (context, state) => RegisterPage(query: state.uri.queryParameters),
          ),
          _page(
            '/verificar-correo',
            (context, state) =>
                VerifyEmailPage(token: state.uri.queryParameters['token']),
          ),
          _page('/mis-ordenes', (context, state) => const OrderHistoryPage()),
          _page('/mi-cuenta', (context, state) => const ProfilePage()),
          _page(
            '/verificar/:codigo',
            (context, state) =>
                VerifyTicketPage(codigo: state.pathParameters['codigo']!),
          ),
          for (final doc in legalDocuments)
            _page(
              doc.path,
              (context, state) =>
                  LegalPage(document: doc, anchor: state.uri.fragment),
            ),
        ],
      ),
      ShellRoute(
        navigatorKey: adminNavigator,
        builder: (context, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          _page(
            '/admin/dashboard',
            (context, state) => const AdminDashboardPage(),
          ),
          _page('/admin/ordenes', (context, state) => const AdminOrdersPage()),
          _page(
            '/admin/reservas',
            (context, state) => const AdminReservationsPage(),
          ),
          _page('/admin/vuelos', (context, state) => const AdminFlightsPage()),
          _page(
            '/admin/aeropuertos',
            (context, state) => const AdminAirportsPage(),
          ),
          _page('/admin/usuarios', (context, state) => const AdminUsersPage()),
          _page(
            '/admin/facturacion',
            (context, state) => const AdminInvoicesPage(),
          ),
          _page(
            '/admin/facturacion-booking',
            (context, state) => const AdminBookingBillingPage(),
          ),
          _page(
            '/admin/auditoria',
            (context, state) =>
                AdminAuditPage(query: state.uri.queryParameters),
          ),
          _page(
            '/admin/webhooks',
            (context, state) =>
                AdminWebhooksPage(query: state.uri.queryParameters),
          ),
          _page(
            '/admin/observabilidad',
            (context, state) => const AdminObservabilityPage(),
          ),
        ],
      ),
    ],
  );
  // El atrás de Android mira si hay un menú o un diálogo abierto en ellos.
  shellNavigatorKeys[router] = [publicNavigator, adminNavigator];
  return router;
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
