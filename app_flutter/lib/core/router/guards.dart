import 'package:ram_alliance_app/core/auth/session.dart';

/// Rutas que solo ve un cliente con cuenta (`RequireCustomer`).
const customerOnlyPaths = ['/mis-ordenes', '/mi-cuenta'];

/// Rutas antiguas del admin que hoy llevan al resumen.
const _adminAliases = {'/admin/proveedores', '/admin/salud'};

bool _isAdminPath(String path) =>
    path == '/admin' || path.startsWith('/admin/');

/// Decide a dónde redirigir. Equivale a `routes/guards.tsx`.
///
/// Las guardas deciden qué mostrar, no qué está permitido: la API valida cada
/// petición y es la barrera real. Devuelve `null` si no hay que redirigir.
///
/// * Sin cuenta de cliente (sin sesión o invitado): `/login?next=<ruta>` en las
///   rutas de cliente y de administración.
/// * Un cliente sin rol ADMIN llega al admin, pero allí ve el aviso de acceso
///   (no una redirección), como en React.
/// * `/admin` y los alias antiguos van a `/admin/dashboard`.
String? appRedirect({required Session? session, required Uri location}) {
  final path = location.path.length > 1 && location.path.endsWith('/')
      ? location.path.substring(0, location.path.length - 1)
      : location.path;

  final needsCustomer = customerOnlyPaths.contains(path) || _isAdminPath(path);
  if (needsCustomer && session?.isCustomer != true) {
    final target = location.hasQuery ? '$path?${location.query}' : path;
    return '/login?next=${Uri.encodeComponent(target)}';
  }

  if (path == '/admin' || _adminAliases.contains(path)) {
    return '/admin/dashboard';
  }
  return null;
}

/// Acepta solo rutas internas como destino tras iniciar sesión (evita
/// redirecciones abiertas a otro sitio).
String safeNext(String? next) {
  if (next == null || next.isEmpty) return '/';
  if (!next.startsWith('/') || next.startsWith('//') || next.contains(r'\')) {
    return '/';
  }
  return next;
}
