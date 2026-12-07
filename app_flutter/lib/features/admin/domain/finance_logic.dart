/// Reglas puras de las páginas de finanzas. Portadas de
/// `frontend/src/lib/auditoria.ts` (etiquetas de facturas) y de
/// `api/endpoints/facturacion-booking.ts` (periodo y filtros).
library;

import 'package:flutter/foundation.dart' show immutable;
import 'package:ram_alliance_app/core/money/money.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';

const _origenFactura = {'ORDEN': 'Vuelo', 'EXPERIENCIA': 'Experiencia'};
const _estadoFactura = {'EMITIDA': 'Emitida', 'ANULADA': 'Anulada'};
const _tipoLinea = {
  'TARIFA': 'Tarifa',
  'EQUIPAJE': 'Equipaje',
  'EXPERIENCIA': 'Experiencia',
};

String origenFacturaLabel(String origen) => _origenFactura[origen] ?? origen;
String estadoFacturaLabel(String estado) => _estadoFactura[estado] ?? estado;
String tipoLineaLabel(String tipo) => _tipoLinea[tipo] ?? tipo;

/// Cuántas facturas pide la lista (las más recientes).
const facturasLimite = 50;

/// Suma importes decimales en unidades menores y devuelve el decimal
/// (`"1.50" + "0.25"` -> `"1.75"`). Un valor ilegible cuenta como cero.
String sumDecimals(Iterable<String> values) {
  var total = const Money.zero();
  for (final v in values) {
    total += Money.tryParse(v) ?? const Money.zero();
  }
  return total.toDecimalString();
}

/// El mes actual en Ecuador: del día 1 a hoy.
({String desde, String hasta}) currentMonthRange([DateTime? now]) {
  final today = todayEcuador(now);
  return (desde: '${today.substring(0, 7)}-01', hasta: today);
}

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Lo que se escribe en el formulario de la conciliación.
@immutable
class ConciliacionForm {
  const ConciliacionForm({
    this.desde = '',
    this.hasta = '',
    this.partnerId = '',
    this.estado = '',
    this.soloAlertas = false,
  });

  /// El formulario con el mes actual, como lo abre React.
  factory ConciliacionForm.currentMonth([DateTime? now]) {
    final r = currentMonthRange(now);
    return ConciliacionForm(desde: r.desde, hasta: r.hasta);
  }

  final String desde;
  final String hasta;
  final String partnerId;
  final String estado;
  final bool soloAlertas;

  @override
  bool operator ==(Object other) =>
      other is ConciliacionForm &&
      other.desde == desde &&
      other.hasta == hasta &&
      other.partnerId == partnerId &&
      other.estado == estado &&
      other.soloAlertas == soloAlertas;

  @override
  int get hashCode => Object.hash(desde, hasta, partnerId, estado, soloAlertas);

  ConciliacionForm copyWith({
    String? desde,
    String? hasta,
    String? partnerId,
    String? estado,
    bool? soloAlertas,
  }) => ConciliacionForm(
    desde: desde ?? this.desde,
    hasta: hasta ?? this.hasta,
    partnerId: partnerId ?? this.partnerId,
    estado: estado ?? this.estado,
    soloAlertas: soloAlertas ?? this.soloAlertas,
  );
}

/// Los filtros que se envían: los vacíos se descartan, los días van como
/// AAAA-MM-DD (días de Ecuador) y `soloAlertas` como `true`.
Map<String, String> toConciliacionFilters(ConciliacionForm f) => {
  if (_day.hasMatch(f.desde)) 'desde': f.desde,
  if (_day.hasMatch(f.hasta)) 'hasta': f.hasta,
  if (f.partnerId.trim().isNotEmpty) 'partnerId': f.partnerId.trim(),
  if (f.estado.isNotEmpty) 'estado': f.estado,
  if (f.soloAlertas) 'soloAlertas': 'true',
};

/// Cuántos filtros cuentan como «activos» en el botón (el periodo no cuenta).
int activeConciliacionFilters(Map<String, String> filters) =>
    filters.keys.where((k) => k != 'desde' && k != 'hasta').length;

/// Equipaje y cambios de fecha, que la tarjeta del resumen junta.
String equipajeYCambios(ConciliacionTotales t) =>
    sumDecimals([t.equipaje, t.cambiosFecha]);

/// Texto del aviso de IVA de una venta (nuestro IVA, el esperado y el de
/// Booking).
String ivaAlertaDetalle(ConciliacionItem i) =>
    'Nuestro IVA ${i.iva ?? '—'} · 15 % de la base ${i.ivaEsperado ?? '—'} · '
    'Booking (incluido) ${i.ivaSegunBooking}';
