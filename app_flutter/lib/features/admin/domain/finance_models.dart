/// Modelos de las páginas de finanzas del back office: facturas y conciliación
/// de Booking. Los importes siguen siendo el string decimal de la API; solo se
/// convierten a unidades menores cuando hay que sumarlos.
library;

String _s(Object? v, [String fallback = '']) => v?.toString() ?? fallback;
int _i(Object? v) => (v as num?)?.toInt() ?? 0;

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  for (final e in (v as List<dynamic>? ?? const []))
    if (e is Map<String, dynamic>) parse(e),
];

/// Un importe con su moneda (`MontoDto`).
class Monto {
  const Monto({this.monto = '0.00', this.moneda = 'USD'});

  factory Monto.fromJson(Object? json) => json is Map<String, dynamic>
      ? Monto(
          monto: _s(json['monto'], '0.00'),
          moneda: _s(json['moneda'], 'USD'),
        )
      : const Monto();

  final String monto;
  final String moneda;
}

/// Una línea de factura (tarifa, equipaje o experiencia).
class FacturaDetalle {
  const FacturaDetalle({
    required this.linea,
    required this.tipo,
    required this.concepto,
    required this.cantidad,
    required this.precioUnitario,
    required this.iva,
    required this.total,
  });

  factory FacturaDetalle.fromJson(Map<String, dynamic> json) => FacturaDetalle(
    linea: _i(json['linea']),
    tipo: _s(json['tipo']),
    concepto: _s(json['concepto']),
    cantidad: _i(json['cantidad']),
    precioUnitario: Monto.fromJson(json['precioUnitario']),
    iva: Monto.fromJson(json['iva']),
    total: Monto.fromJson(json['total']),
  );

  final int linea;
  final String tipo;
  final String concepto;
  final int cantidad;
  final Monto precioUnitario;
  final Monto iva;
  final Monto total;
}

/// Una factura de vuelo o de experiencia (`GET /admin/facturas[/{numero}]`).
/// [detalles] solo viene en el detalle.
class Factura {
  const Factura({
    required this.numeroFactura,
    required this.estado,
    required this.emitidaEn,
    required this.origen,
    required this.referencia,
    required this.subtotal,
    required this.iva,
    required this.total,
    this.detalles = const [],
  });

  factory Factura.fromJson(Map<String, dynamic> json) => Factura(
    numeroFactura: _s(json['numeroFactura']),
    estado: _s(json['estado']),
    emitidaEn: _s(json['emitidaEn']),
    origen: _s(json['origen']),
    referencia: _s(json['referencia']),
    subtotal: Monto.fromJson(json['subtotal']),
    iva: Monto.fromJson(json['iva']),
    total: Monto.fromJson(json['total']),
    detalles: _list(json['detalles'], FacturaDetalle.fromJson),
  );

  final String numeroFactura;
  final String estado;
  final String emitidaEn;
  final String origen;
  final String referencia;
  final Monto subtotal;
  final Monto iva;
  final Monto total;
  final List<FacturaDetalle> detalles;

  bool get emitida => estado == 'EMITIDA';
}

/// Las facturas más recientes y el total de las emitidas de esa lista.
class FacturasPagina {
  const FacturasPagina({required this.items, required this.totalEmitido});

  factory FacturasPagina.fromJson(Map<String, dynamic> json) => FacturasPagina(
    items: _list(json['items'], Factura.fromJson),
    totalEmitido: Monto.fromJson(json['totalEmitido']),
  );

  final List<Factura> items;
  final Monto totalEmitido;
}

// ---------------------------------------------------------------------------
// Conciliación de Booking
// ---------------------------------------------------------------------------

/// La nota de crédito que se deriva de una cancelación.
class NotaCredito {
  const NotaCredito({
    required this.numero,
    required this.reembolso,
    required this.penalidad,
  });

  factory NotaCredito.fromJson(Map<String, dynamic> json) => NotaCredito(
    numero: _s(json['numero']),
    reembolso: _s(json['reembolso'], '0.00'),
    penalidad: _s(json['penalidad'], '0.00'),
  );

  final String numero;
  final String reembolso;
  final String penalidad;
}

/// Una venta del socio como línea de factura. Los campos de impuestos son
/// `null` en ventas antiguas sin impuestos guardados.
class ConciliacionItem {
  const ConciliacionItem({
    required this.bookingId,
    required this.pnr,
    required this.fecha,
    required this.paymentReference,
    required this.estado,
    required this.moneda,
    required this.total,
    required this.ivaSegunBooking,
    this.partnerOrderId,
    this.base,
    this.iva,
    this.ivaEsperado,
    this.ivaAlerta = false,
    this.notaCredito,
  });

  factory ConciliacionItem.fromJson(Map<String, dynamic> json) =>
      ConciliacionItem(
        bookingId: _s(json['bookingId']),
        pnr: _s(json['pnr']),
        fecha: _s(json['fecha']),
        partnerOrderId: json['partnerOrderId'] as String?,
        paymentReference: _s(json['paymentReference']),
        estado: _s(json['estado']),
        moneda: _s(json['moneda'], 'USD'),
        base: json['base'] as String?,
        iva: json['iva'] as String?,
        ivaEsperado: json['ivaEsperado'] as String?,
        ivaSegunBooking: _s(json['ivaSegunBooking'], '0.00'),
        ivaAlerta: json['ivaAlerta'] == true,
        total: _s(json['total'], '0.00'),
        notaCredito: json['notaCredito'] is Map<String, dynamic>
            ? NotaCredito.fromJson(json['notaCredito'] as Map<String, dynamic>)
            : null,
      );

  final String bookingId;
  final String pnr;

  /// Día de Ecuador (AAAA-MM-DD).
  final String fecha;
  final String? partnerOrderId;
  final String paymentReference;
  final String estado;
  final String moneda;
  final String? base;
  final String? iva;
  final String? ivaEsperado;
  final String ivaSegunBooking;
  final bool ivaAlerta;
  final String total;
  final NotaCredito? notaCredito;
}

class ConciliacionPagina {
  const ConciliacionPagina({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limite,
  });

  factory ConciliacionPagina.fromJson(Map<String, dynamic> json) =>
      ConciliacionPagina(
        items: _list(json['items'], ConciliacionItem.fromJson),
        total: _i(json['total']),
        pagina: _i(json['pagina']) == 0 ? 1 : _i(json['pagina']),
        limite: _i(json['limite']) == 0 ? 25 : _i(json['limite']),
      );

  final List<ConciliacionItem> items;
  final int total;
  final int pagina;
  final int limite;

  int get totalPaginas => total <= 0 ? 1 : (total / limite).ceil();
}

/// Totales de un periodo o de un día.
class ConciliacionTotales {
  const ConciliacionTotales({
    this.ventas = 0,
    this.base = '0.00',
    this.iva = '0.00',
    this.total = '0.00',
    this.cancelaciones = 0,
    this.reembolsos = '0.00',
    this.penalidades = '0.00',
    this.equipaje = '0.00',
    this.cambiosFecha = '0.00',
    this.neto = '0.00',
    this.alertasIva = 0,
  });

  factory ConciliacionTotales.fromJson(Map<String, dynamic> json) =>
      ConciliacionTotales(
        ventas: _i(json['ventas']),
        base: _s(json['base'], '0.00'),
        iva: _s(json['iva'], '0.00'),
        total: _s(json['total'], '0.00'),
        cancelaciones: _i(json['cancelaciones']),
        reembolsos: _s(json['reembolsos'], '0.00'),
        penalidades: _s(json['penalidades'], '0.00'),
        equipaje: _s(json['equipaje'], '0.00'),
        cambiosFecha: _s(json['cambiosFecha'], '0.00'),
        neto: _s(json['neto'], '0.00'),
        alertasIva: _i(json['alertasIva']),
      );

  final int ventas;
  final String base;
  final String iva;
  final String total;
  final int cancelaciones;
  final String reembolsos;
  final String penalidades;
  final String equipaje;
  final String cambiosFecha;
  final String neto;
  final int alertasIva;
}

class ConciliacionDia {
  const ConciliacionDia({required this.fecha, required this.totales});

  factory ConciliacionDia.fromJson(Map<String, dynamic> json) =>
      ConciliacionDia(
        fecha: _s(json['fecha']),
        totales: ConciliacionTotales.fromJson(json),
      );

  final String fecha;
  final ConciliacionTotales totales;
}

class ConciliacionResumen {
  const ConciliacionResumen({
    required this.moneda,
    required this.total,
    required this.dias,
    required this.truncado,
  });

  factory ConciliacionResumen.fromJson(Map<String, dynamic> json) =>
      ConciliacionResumen(
        moneda: _s(json['moneda'], 'USD'),
        total: json['total'] is Map<String, dynamic>
            ? ConciliacionTotales.fromJson(
                json['total'] as Map<String, dynamic>,
              )
            : const ConciliacionTotales(),
        dias: _list(json['dias'], ConciliacionDia.fromJson),
        truncado: json['truncado'] == true,
      );

  final String moneda;
  final ConciliacionTotales total;
  final List<ConciliacionDia> dias;

  /// El resumen se calculó con las primeras 5000 ventas del periodo.
  final bool truncado;
}
