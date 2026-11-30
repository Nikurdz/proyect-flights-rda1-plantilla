/// Registro central de las operaciones de la API `/api/v1` que consume la app
/// (método y ruta, con `{param}` por cada variable). Es la lista que
/// `test/contract/api_contract_test.dart` compara con
/// `contracts/vuelos-ecommerce-openapi.yaml`, y a la vez la que ese mismo test
/// compara con lo que de verdad llaman los repositorios (`data/*.dart`): si se
/// añade una llamada sin registrarla, o se registra una que nadie llama, el
/// test falla.
///
/// Es el equivalente en Dart del contrato consumidor (Pact) que tiene el
/// frontend React hasta el cambio: decisión del plan, opción (a).
library;

import 'package:flutter/foundation.dart' show immutable;

@immutable
class ApiEndpoint {
  const ApiEndpoint(this.method, this.path);

  /// `GET`, `POST`, `PUT`, `PATCH` o `DELETE`.
  final String method;

  /// Sin `/api/v1` ni barra inicial; las variables van como `{id}`.
  final String path;

  @override
  String toString() => '$method /$path';

  @override
  bool operator ==(Object other) =>
      other is ApiEndpoint && other.method == method && other.path == path;

  @override
  int get hashCode => Object.hash(method, path);
}

const kApiEndpoints = <ApiEndpoint>[
  // Identidad y cuenta
  ApiEndpoint('POST', 'auth/login'),
  ApiEndpoint('POST', 'auth/invitado'),
  ApiEndpoint('POST', 'auth/verificar-correo'),
  ApiEndpoint('POST', 'clientes'),
  ApiEndpoint('GET', 'clientes/me'),
  ApiEndpoint('PUT', 'clientes/me/preferencias'),
  ApiEndpoint('GET', 'clientes/me/ordenes'),
  ApiEndpoint('POST', 'clientes/me/ordenes'),
  // Catálogo y mercados
  ApiEndpoint('GET', 'localidades'),
  ApiEndpoint('GET', 'disponibilidad'),
  ApiEndpoint('GET', 'itinerarios/{id}/tarifas'),
  ApiEndpoint('GET', 'mercados/{codigo}'),
  // Ofertas y compra
  ApiEndpoint('POST', 'ofertas'),
  ApiEndpoint('GET', 'ofertas/{id}'),
  ApiEndpoint('GET', 'ofertas/{id}/asientos'),
  ApiEndpoint('GET', 'ofertas/{id}/medios-pago'),
  ApiEndpoint('PUT', 'ofertas/{id}/pasajeros'),
  ApiEndpoint('PUT', 'ofertas/{id}/facturacion'),
  ApiEndpoint('POST', 'ofertas/{id}/condiciones'),
  ApiEndpoint('POST', 'ofertas/{id}/revalidacion'),
  ApiEndpoint('POST', 'ofertas/{id}/aceptacion-precio'),
  ApiEndpoint('POST', 'ofertas/{id}/compra'),
  // Órdenes y billetes
  ApiEndpoint('GET', 'ordenes'),
  ApiEndpoint('GET', 'ordenes/{numero}'),
  ApiEndpoint('GET', 'tickets/verificar'),
  // Experiencias
  ApiEndpoint('GET', 'experiencias'),
  ApiEndpoint('GET', 'experiencias/{id}'),
  ApiEndpoint('POST', 'experiencias/{id}/reservas'),
  ApiEndpoint('GET', 'reservas-externas'),
  ApiEndpoint('POST', 'reservas-externas/{id}/cancelar'),
  // Administración: ventas y operación
  ApiEndpoint('GET', 'admin/dashboard'),
  ApiEndpoint('GET', 'admin/ordenes'),
  ApiEndpoint('GET', 'admin/reservas'),
  ApiEndpoint('GET', 'admin/reservas/{id}'),
  ApiEndpoint('GET', 'admin/reservas/export.csv'),
  ApiEndpoint('POST', 'admin/reservas/{id}/check-in'),
  ApiEndpoint('GET', 'admin/reservas/{id}/cotizacion-cancelacion'),
  ApiEndpoint('POST', 'admin/reservas/{id}/cancelar'),
  ApiEndpoint('GET', 'admin/vuelos'),
  ApiEndpoint('POST', 'admin/vuelos'),
  ApiEndpoint('PATCH', 'admin/vuelos/{id}'),
  ApiEndpoint('DELETE', 'admin/vuelos/{id}'),
  ApiEndpoint('GET', 'admin/vuelos/{id}/asientos'),
  ApiEndpoint('POST', 'admin/vuelos/{id}/cancelar'),
  ApiEndpoint('POST', 'admin/vuelos/{id}/reprogramar'),
  ApiEndpoint('PATCH', 'admin/vuelos/{id}/estado'),
  ApiEndpoint('GET', 'admin/aeropuertos'),
  ApiEndpoint('POST', 'admin/aeropuertos'),
  // Administración: finanzas y sistema
  ApiEndpoint('GET', 'admin/facturas'),
  ApiEndpoint('GET', 'admin/facturas/{numero}'),
  ApiEndpoint('GET', 'admin/facturacion-booking'),
  ApiEndpoint('GET', 'admin/facturacion-booking/resumen'),
  ApiEndpoint('GET', 'admin/facturacion-booking/export.csv'),
  ApiEndpoint('GET', 'admin/usuarios'),
  ApiEndpoint('POST', 'admin/usuarios'),
  ApiEndpoint('PUT', 'admin/usuarios/{id}/roles'),
  ApiEndpoint('GET', 'admin/trazabilidad'),
  ApiEndpoint('GET', 'admin/trazabilidad/export.csv'),
  ApiEndpoint('GET', 'admin/trazabilidad/flujo'),
  ApiEndpoint('GET', 'admin/trazabilidad/mapa'),
  ApiEndpoint('GET', 'admin/webhooks/suscripciones'),
  ApiEndpoint('GET', 'admin/webhooks/entregas'),
  ApiEndpoint('POST', 'admin/webhooks/entregas/{id}/reintentar'),
  ApiEndpoint('GET', 'admin/observabilidad/resumen'),
  ApiEndpoint('GET', 'admin/observabilidad/runtime'),
];
