// Datos de prueba de las páginas de finanzas y sistema (F5): la forma es la de
// las respuestas reales de la API local.

Map<String, Object?> facturaJson(
  String numero, {
  String estado = 'EMITIDA',
  String origen = 'ORDEN',
  bool detalles = false,
}) => {
  'numeroFactura': numero,
  'estado': estado,
  'emitidaEn': '2026-11-30T15:35:40.986Z',
  'origen': origen,
  'referencia': '1013ca54-42af-468d-be50-7b9c036bb73c',
  'subtotal': {'moneda': 'USD', 'monto': '68.00'},
  'iva': {'moneda': 'USD', 'monto': '10.20'},
  'total': {'moneda': 'USD', 'monto': '78.20'},
  if (detalles)
    'detalles': [
      {
        'linea': 1,
        'tipo': 'TARIFA',
        'concepto': 'Vuelo LA2500 UIO-GYE · adulto',
        'cantidad': 1,
        'precioUnitario': {'moneda': 'USD', 'monto': '68.00'},
        'iva': {'moneda': 'USD', 'monto': '10.20'},
        'total': {'moneda': 'USD', 'monto': '78.20'},
      },
      {
        'linea': 2,
        'tipo': 'EQUIPAJE',
        'concepto': 'Maleta extra',
        'cantidad': 2,
        'precioUnitario': {'moneda': 'USD', 'monto': '10.00'},
        'iva': {'moneda': 'USD', 'monto': '3.00'},
        'total': {'moneda': 'USD', 'monto': '23.00'},
      },
    ],
};

Map<String, Object?> facturasJson() => {
  'items': [
    facturaJson('FAC-TVNH7WDX2L'),
    facturaJson('FAC-JVB4MJXC7C', estado: 'ANULADA', origen: 'EXPERIENCIA'),
  ],
  'totalEmitido': {'moneda': 'USD', 'monto': '78.20'},
};

Map<String, Object?> conciliacionItemJson(
  String pnr, {
  bool alerta = false,
  bool cancelada = false,
}) => {
  'bookingId': 'b-$pnr',
  'pnr': pnr,
  'fecha': '2026-11-30',
  'partnerOrderId': 'ord-$pnr',
  'paymentReference': 'auth_af52df358f08496dae72ec28',
  'estado': cancelada ? 'CANCELLED' : 'CONFIRMED',
  'moneda': 'USD',
  'base': '68.00',
  'iva': alerta ? '9.00' : '10.20',
  'ivaEsperado': '10.20',
  'ivaSegunBooking': '10.20',
  'diferenciaConBooking': alerta ? '1.20' : '0.00',
  'ivaAlerta': alerta,
  'total': '78.20',
  'notaCredito': cancelada
      ? {'numero': 'NC-$pnr', 'reembolso': '10.20', 'penalidad': '68.00'}
      : null,
  'equipaje': '0.00',
  'cambiosFecha': {'diferencias': '0.00', 'cargo': '0.00'},
};

Map<String, Object?> conciliacionJson({int pagina = 1}) => {
  'items': [
    conciliacionItemJson('AAA111', alerta: true),
    conciliacionItemJson('BBB222', cancelada: true),
  ],
  'total': 40,
  'pagina': pagina,
  'limite': 25,
};

Map<String, Object?> conciliacionResumenJson({bool truncado = false}) => {
  'periodo': {
    'desde': '2026-11-01',
    'hasta': '2026-11-30',
    'zonaHoraria': 'America/Guayaquil',
  },
  'moneda': 'USD',
  'total': {
    'ventas': 2,
    'base': '136.00',
    'iva': '19.20',
    'total': '156.40',
    'cancelaciones': 1,
    'reembolsos': '10.20',
    'penalidades': '68.00',
    'equipaje': '1.50',
    'cambiosFecha': '0.25',
    'neto': '146.20',
    'alertasIva': 1,
  },
  'dias': [
    {
      'fecha': '2026-11-30',
      'ventas': 2,
      'base': '136.00',
      'iva': '19.20',
      'total': '156.40',
      'cancelaciones': 1,
      'reembolsos': '10.20',
      'penalidades': '68.00',
      'equipaje': '1.50',
      'cambiosFecha': '0.25',
      'neto': '146.20',
      'alertasIva': 1,
    },
  ],
  'truncado': truncado,
};

Map<String, Object?> usuarioJson(
  String id,
  String correo, {
  List<String> roles = const ['CUSTOMER'],
  bool bloqueada = false,
  bool verificado = true,
}) => {
  'clienteId': id,
  'correo': correo,
  'nombres': 'Nombre',
  'apellidos': 'Apellido $id',
  'roles': roles,
  'correoVerificado': verificado,
  'bloqueada': bloqueada,
  'creadoEn': '2026-11-30T17:29:07.901Z',
};

/// El administrador de la sesión de prueba es `cli-1` (sub del JWT).
Map<String, Object?> usuariosJson({int pagina = 1}) => {
  'items': [
    usuarioJson('cli-1', 'admin@example.com', roles: ['CUSTOMER', 'ADMIN']),
    usuarioJson('cli-2', 'lucia@example.com', verificado: false),
    usuarioJson('cli-3', 'bloqueada@example.com', bloqueada: true),
    usuarioJson(
      'cli-4',
      'otro.admin@example.com',
      roles: ['CUSTOMER', 'ADMIN'],
    ),
  ],
  'total': 60,
  'pagina': pagina,
  'limite': 25,
};

Map<String, Object?> suscripcionesJson() => {
  'items': [
    {
      'suscripcionId': 's-1',
      'owner': 'partner:booking',
      'url': 'https://booking.example.com/hooks',
      'eventos': ['booking.cancelled', 'booking.confirmed'],
      'activa': true,
      'apiVersion': 2,
      'creadaEn': '2026-11-30T15:00:00.000Z',
      'entregas': {'pendientes': 1, 'entregadas': 9, 'muertas': 2},
    },
  ],
};

Map<String, Object?> entregaJson(
  String id,
  String estado, {
  String tipo = 'booking.cancelled',
  int? codigo = 503,
}) => {
  'deliveryId': id,
  'suscripcionId': 's-1',
  'owner': 'partner:booking',
  'url': 'https://booking.example.com/hooks',
  'eventId': 'evt-$id',
  'tipo': tipo,
  'estado': estado,
  'intentos': 3,
  'proximoIntento': estado == 'PENDING' ? '2026-11-30T18:30:00.000Z' : null,
  'ultimoCodigo': estado == 'DELIVERED' ? 200 : codigo,
  'ultimoError': estado == 'DEAD' ? 'connect ECONNREFUSED 10.0.0.1:443' : null,
  'creadaEn': '2026-11-30T15:36:00.000Z',
  'entregadaEn': estado == 'DELIVERED' ? '2026-11-30T15:36:05.000Z' : null,
  'bookingId': 'b-1',
  'pnr': 'BMV9XB',
  'partnerOrderId': 'ord-77',
};

Map<String, Object?> entregasJson({String? estado, int pagina = 1}) => {
  'items': [
    if (estado == null || estado == 'DEAD') entregaJson('d-1', 'DEAD'),
    if (estado == null || estado == 'PENDING') entregaJson('d-2', 'PENDING'),
    if (estado == null || estado == 'DELIVERED')
      entregaJson('d-3', 'DELIVERED'),
  ],
  'total': 45,
  'pagina': pagina,
  'limite': 20,
};

Map<String, Object?> trazaItemJson(
  String id, {
  String fuente = 'evento',
  String tipo = 'acceso.login',
  String estado = 'OK',
  String correlation = 'corr-1',
  bool pasos = false,
}) => {
  'fuente': fuente,
  'id': id,
  'en': '2026-11-30T18:06:45.844Z',
  'correlationId': correlation,
  'tipo': tipo,
  'estado': estado,
  'actorId': '0c51bfe7-793b-4671-86a4-171a1193ee44',
  'actorTipo': 'ADMIN',
  'entidad': 'acceso',
  'referencia': 'ref-$id',
  'numero': fuente == 'saga' ? 'ORD-888E4T58TB' : null,
  'origen': 'web',
  'destino': 'identidad',
  'resumen': 'estado=OK roles=CUSTOMER|ADMIN',
  if (pasos)
    'pasos': [
      {
        'secuencia': 2,
        'nombre': 'AUTORIZAR_PAGO',
        'estado': 'OK',
        'detalle': null,
        'duracionMs': 15,
        'en': '2026-11-30T15:35:40.984Z',
      },
      {
        'secuencia': 1,
        'nombre': 'REVALIDAR_PRECIO',
        'estado': 'FALLIDO',
        'detalle': 'El precio cambió',
        'duracionMs': 1400,
        'en': '2026-11-30T15:35:40.969Z',
      },
    ],
};

Map<String, Object?> trazaJson({String? antes}) => antes == null
    ? {
        'items': [
          trazaItemJson('e1'),
          trazaItemJson(
            's1',
            fuente: 'saga',
            tipo: 'compra-vuelo',
            estado: 'COMPENSADA',
            correlation: 'corr-2',
            pasos: true,
          ),
        ],
        'siguiente': '2026-11-30T18:04:38.804Z',
      }
    : {
        'items': [trazaItemJson('e3', tipo: 'acceso.logout')],
        'siguiente': null,
      };

Map<String, Object?> flujoJson() => {
  'nodos': [
    {'id': 'web', 'etiqueta': 'Cliente web', 'tipo': 'cliente'},
    {'id': 'api', 'etiqueta': 'API Vuelos', 'tipo': 'servicio'},
    {'id': 'pagos', 'etiqueta': 'Pagos', 'tipo': 'servicio'},
  ],
  'aristas': [
    {
      'desde': 'web',
      'hasta': 'api',
      'etiqueta': 'Solicitud',
      'fuente': 'solicitud',
      'estado': 'OK',
      'ms': null,
      'en': '2026-11-30T15:35:40.952Z',
      'correlationId': 'corr-2',
      'orden': 1,
    },
    {
      'desde': 'api',
      'hasta': 'pagos',
      'etiqueta': 'AUTORIZAR_PAGO',
      'fuente': 'saga',
      'estado': 'ERROR',
      'ms': 15,
      'en': '2026-11-30T15:35:40.984Z',
      'correlationId': 'corr-2',
      'orden': 2,
    },
    {
      'desde': 'pagos',
      'hasta': 'api',
      'etiqueta': 'PagoAutorizado',
      'fuente': 'evento',
      'estado': 'OK',
      'ms': null,
      'en': '2026-11-30T15:35:40.990Z',
      'correlationId': 'corr-2',
      'orden': 3,
    },
    {
      'desde': 'api',
      'hasta': 'api',
      'etiqueta': 'Auditoría',
      'fuente': 'evento',
      'estado': 'OK',
      'ms': 3,
      'en': '2026-11-30T15:35:41.000Z',
      'correlationId': 'corr-2',
      'orden': 4,
    },
  ],
  'correlaciones': ['corr-2', 'corr-3'],
  'truncado': false,
};

Map<String, Object?> mapaJson() => {
  'nodos': [
    {'id': 'web', 'etiqueta': 'Cliente web', 'tipo': 'cliente'},
    {'id': 'api', 'etiqueta': 'API Vuelos', 'tipo': 'servicio'},
    {'id': 'booking', 'etiqueta': 'Booking', 'tipo': 'externo'},
  ],
  'enlaces': [
    {'desde': 'web', 'hasta': 'api', 'total': 11, 'errores': 0},
    {'desde': 'api', 'hasta': 'booking', 'total': 9, 'errores': 2},
  ],
};

Map<String, Object?> obsResumenJson({int capturaPendiente = 0}) => {
  'ventana': '24h',
  'generadoEn': '2026-11-30T18:06:58.564Z',
  'desde': '2026-11-29T18:06:58.564Z',
  'ordenes': {
    'total': 3,
    'porEstado': {'EMITIDA': 3},
  },
  'ingresos': [
    {'moneda': 'USD', 'monto': '239.20', 'ordenes': 3},
  ],
  'pagos': {
    'total': 3,
    'porEstado': {'CAPTURADO': 3},
  },
  'tasas': {
    'rechazoDePago': 0.2,
    'antifraude': 0,
    'compensacion': 0.012,
    'notificacionesFallidas': 0,
  },
  'pendientes': {
    'capturaPendiente': capturaPendiente,
    'anulacionPendiente': 0,
    'reembolsoPendiente': 0,
    'autorizadoSinCaptura': 0,
    'emitidasSinConfirmacion': 0,
  },
  'webhooks': {'entregasPendientes': 0, 'entregasMuertas': 0},
  'ofertas': {
    'total': 4,
    'porEstado': {'PAGADA': 3, 'VENCIDA': 1},
  },
  'notificaciones': {
    'total': 5,
    'porEstado': {'ENVIADO': 5},
  },
  'holds': {
    'total': 4,
    'porEstado': {'CONSUMED': 3, 'EXPIRED': 1},
    'vencidosSinLiberar': 0,
  },
  'inventario': {
    'vuelosFuturos': 15975,
    'asientosLibres': 1480768,
    'capacidad': 2171340,
    'ocupacion': 0.318,
  },
  'idempotencia': {'enCurso': 0, 'respuestasConError5xx': 0},
  'auditoriaReciente': [
    {
      'id': 'a1',
      'entidad': 'vuelo',
      'entidadId': 'f-1',
      'accion': 'CREAR',
      'creadoEn': '2026-11-30T17:00:00.000Z',
    },
  ],
};

Map<String, Object?> obsRuntimeJson({int serverErrors = 1}) => {
  'startedAt': '2026-11-30T17:28:56.479Z',
  'uptimeSeconds': 3725,
  'requests': {'total': 39, 'clientErrors': 1, 'serverErrors': serverErrors},
  'rateLimited': 2,
  'routes': [
    {
      'route': 'POST /api/v1/auth/login',
      'count': 6,
      'clientErrors': 1,
      'serverErrors': 0,
      'avgMs': 31,
      'maxMs': 39,
    },
    {
      'route': 'GET /api/v1/admin/vuelos',
      'count': 3,
      'clientErrors': 0,
      'serverErrors': serverErrors,
      'avgMs': 14,
      'maxMs': 190,
    },
  ],
  'problemCodes': {'VALIDATION_FAILED': 1},
  'events': {'ClienteRegistrado': 1},
  'consumerFailures': {'ClienteRegistrado': 1},
  'jobs': {
    'webhook-dispatcher': {
      'runs': 60,
      'failures': 0,
      'lastRunAt': '2026-11-30T18:06:44.282Z',
      'lastDurationMs': 13,
      'lastResult': {'delivered': 0},
      'lastError': null,
    },
    'reconciliacion': {
      'runs': 2,
      'failures': 1,
      'lastRunAt': '2026-11-30T17:38:58.284Z',
      'lastDurationMs': 12,
      'lastResult': null,
      'lastError': 'timeout',
    },
  },
  'integrations': {
    'booking-webhook': {
      'estado': 'SUSCRITO',
      'owner': 'partner:booking',
      'destino': 'https://booking.example.com/hooks',
      'suscripcionId': 's-1',
      'updatedAt': '2026-11-30T17:29:00.000Z',
    },
    'booking-stock': {
      'modo': 'HTTP',
      'destino': 'https://booking.example.com/stock',
      'serviceId': 'NODE_VUE_RAM_ALLIANCE',
      'horizonteDias': 14,
      'ultimaRonda': {
        'en': '2026-11-30T18:00:00.000Z',
        'enviados': 8,
        'rechazados': 1,
        'fallidos': 0,
        'sinIntentar': 3,
        'total': 12,
      },
      'ultimoRechazo': {'en': '2026-11-30T18:00:00.000Z', 'detalle': 'vuelo X'},
      'vuelosEnEspera': 2,
      'vuelosEnviadosAlgunaVez': 40,
      'updatedAt': '2026-11-30T18:00:00.000Z',
    },
  },
};
