import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Una página del back office.
class AdminNavItem {
  const AdminNavItem(this.label, this.to, this.icon);

  final String label;
  final String to;
  final IconData icon;
}

/// Un grupo del menú del back office.
class AdminNavGroup {
  const AdminNavGroup(this.label, this.items);

  final String label;
  final List<AdminNavItem> items;
}

/// Estructura del back office (igual que `admin-nav.ts`): cuatro grupos.
const adminNav = <AdminNavGroup>[
  AdminNavGroup('Ventas', [
    AdminNavItem('Resumen', '/admin/dashboard', LucideIcons.layoutDashboard),
    AdminNavItem('Órdenes', '/admin/ordenes', LucideIcons.receipt),
    AdminNavItem(
      'Reservas de mostrador',
      '/admin/reservas',
      LucideIcons.ticket,
    ),
  ]),
  AdminNavGroup('Operación', [
    AdminNavItem('Vuelos', '/admin/vuelos', LucideIcons.plane),
    AdminNavItem('Aeropuertos', '/admin/aeropuertos', LucideIcons.mapPin),
  ]),
  AdminNavGroup('Finanzas', [
    AdminNavItem('Facturas', '/admin/facturacion', LucideIcons.fileText),
    AdminNavItem(
      'Conciliación Booking',
      '/admin/facturacion-booking',
      LucideIcons.scale,
    ),
  ]),
  AdminNavGroup('Sistema', [
    AdminNavItem('Usuarios', '/admin/usuarios', LucideIcons.users),
    AdminNavItem('Webhooks', '/admin/webhooks', LucideIcons.webhook),
    AdminNavItem('Trazabilidad', '/admin/auditoria', LucideIcons.activity),
    AdminNavItem('Observabilidad', '/admin/observabilidad', LucideIcons.eye),
  ]),
];

/// El ítem cuya ruta contiene [pathname] (nombre de la página actual).
AdminNavItem? currentAdminItem(String pathname) {
  for (final group in adminNav) {
    for (final item in group.items) {
      if (pathname == item.to || pathname.startsWith('${item.to}/')) {
        return item;
      }
    }
  }
  return null;
}
