import 'dart:convert';

/// Tipo de sesión: cliente con cuenta o invitado.
enum SessionKind { customer, guest }

/// Quién dice el token que somos. Se decodifica **sin verificar la firma**:
/// solo sirve para decidir qué mostrar; la API vuelve a validar cada petición.
class Session {
  const Session({
    required this.kind,
    required this.roles,
    required this.ownerId,
    required this.isAdmin,
    required this.expiresAt,
  });

  /// Lee el JWT. Devuelve `null` si no hay token, no se puede leer o venció.
  static Session? fromToken(String? token, {DateTime? now}) {
    if (token == null || token.isEmpty) return null;
    final payload = decodePayload(token);
    if (payload == null) return null;

    final exp = payload['exp'];
    if (exp is! num || exp == 0) return null;
    final expiresAt = DateTime.fromMillisecondsSinceEpoch(
      (exp * 1000).toInt(),
      isUtc: true,
    );
    if (!expiresAt.isAfter((now ?? DateTime.now()).toUtc())) return null;

    final kind = payload['kind'] == 'customer'
        ? SessionKind.customer
        : SessionKind.guest;
    final rawRoles = payload['roles'];
    final roles = rawRoles is List
        ? rawRoles.map((r) => r.toString()).toList()
        : <String>[];
    return Session(
      kind: kind,
      roles: roles,
      ownerId: (payload['sub'] ?? '').toString(),
      isAdmin: kind == SessionKind.customer && roles.contains('ADMIN'),
      expiresAt: expiresAt,
    );
  }

  final SessionKind kind;
  final List<String> roles;
  final String ownerId;
  final bool isAdmin;
  final DateTime expiresAt;

  bool get isCustomer => kind == SessionKind.customer;
  bool get isGuest => kind == SessionKind.guest;
}

/// Cuerpo (payload) del JWT, o `null` si el token no es legible.
Map<String, dynamic>? decodePayload(String token) {
  try {
    final parts = token.split('.');
    if (parts.length < 2 || parts[1].isEmpty) return null;
    final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final decoded = jsonDecode(json);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on Object {
    return null;
  }
}
