/// Modelos de las páginas de sistema del back office: usuarios, webhooks y
/// observabilidad. Se leen a mano (la API no los declara en su contrato).
library;

String _s(Object? v, [String fallback = '']) => v?.toString() ?? fallback;
int _i(Object? v) => (v as num?)?.toInt() ?? 0;

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  for (final e in (v as List<dynamic>? ?? const []))
    if (e is Map<String, dynamic>) parse(e),
];

Map<String, int> _counts(Object? v) => {
  if (v is Map<String, dynamic>)
    for (final e in v.entries) e.key: (e.value as num?)?.toInt() ?? 0,
};

// ---------------------------------------------------------------------------
// Usuarios
// ---------------------------------------------------------------------------

class AdminUsuario {
  const AdminUsuario({
    required this.clienteId,
    required this.correo,
    required this.nombres,
    required this.apellidos,
    required this.roles,
    required this.correoVerificado,
    required this.bloqueada,
    required this.creadoEn,
  });

  factory AdminUsuario.fromJson(Map<String, dynamic> json) => AdminUsuario(
    clienteId: _s(json['clienteId']),
    correo: _s(json['correo']),
    nombres: _s(json['nombres']),
    apellidos: _s(json['apellidos']),
    roles: [
      for (final r in (json['roles'] as List<dynamic>? ?? const [])) _s(r),
    ],
    correoVerificado: json['correoVerificado'] == true,
    bloqueada: json['bloqueada'] == true,
    creadoEn: _s(json['creadoEn']),
  );

  final String clienteId;
  final String correo;
  final String nombres;
  final String apellidos;
  final List<String> roles;
  final bool correoVerificado;
  final bool bloqueada;
  final String creadoEn;

  bool get esAdministrador => roles.contains('ADMIN');
  String get nombreCompleto => '$nombres $apellidos'.trim();
}

class UsuariosPagina {
  const UsuariosPagina({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limite,
  });

  factory UsuariosPagina.fromJson(Map<String, dynamic> json) => UsuariosPagina(
    items: _list(json['items'], AdminUsuario.fromJson),
    total: _i(json['total']),
    pagina: _i(json['pagina']) == 0 ? 1 : _i(json['pagina']),
    limite: _i(json['limite']) == 0 ? 25 : _i(json['limite']),
  );

  final List<AdminUsuario> items;
  final int total;
  final int pagina;
  final int limite;
}

// ---------------------------------------------------------------------------
// Webhooks
// ---------------------------------------------------------------------------

/// Estados de una entrega (`PENDING`, `DELIVERED`, `DEAD`).
const estadosEntrega = ['PENDING', 'DELIVERED', 'DEAD'];

class WebhookEntregasConteo {
  const WebhookEntregasConteo({
    this.pendientes = 0,
    this.entregadas = 0,
    this.muertas = 0,
  });

  factory WebhookEntregasConteo.fromJson(Object? json) =>
      json is Map<String, dynamic>
      ? WebhookEntregasConteo(
          pendientes: _i(json['pendientes']),
          entregadas: _i(json['entregadas']),
          muertas: _i(json['muertas']),
        )
      : const WebhookEntregasConteo();

  final int pendientes;
  final int entregadas;
  final int muertas;
}

class WebhookSuscripcion {
  const WebhookSuscripcion({
    required this.suscripcionId,
    required this.owner,
    required this.url,
    required this.eventos,
    required this.activa,
    required this.apiVersion,
    required this.entregas,
    this.creadaEn,
  });

  factory WebhookSuscripcion.fromJson(Map<String, dynamic> json) =>
      WebhookSuscripcion(
        suscripcionId: _s(json['suscripcionId']),
        owner: _s(json['owner']),
        url: _s(json['url']),
        eventos: [
          for (final e in (json['eventos'] as List<dynamic>? ?? const []))
            _s(e),
        ],
        activa: json['activa'] == true,
        apiVersion: _i(json['apiVersion']),
        creadaEn: json['creadaEn'] as String?,
        entregas: WebhookEntregasConteo.fromJson(json['entregas']),
      );

  final String suscripcionId;
  final String owner;
  final String url;
  final List<String> eventos;
  final bool activa;
  final int apiVersion;
  final String? creadaEn;
  final WebhookEntregasConteo entregas;
}

class WebhookEntrega {
  const WebhookEntrega({
    required this.deliveryId,
    required this.suscripcionId,
    required this.eventId,
    required this.tipo,
    required this.estado,
    required this.intentos,
    this.owner,
    this.url,
    this.proximoIntento,
    this.ultimoCodigo,
    this.ultimoError,
    this.creadaEn,
    this.entregadaEn,
    this.pnr,
    this.partnerOrderId,
  });

  factory WebhookEntrega.fromJson(Map<String, dynamic> json) => WebhookEntrega(
    deliveryId: _s(json['deliveryId']),
    suscripcionId: _s(json['suscripcionId']),
    owner: json['owner'] as String?,
    url: json['url'] as String?,
    eventId: _s(json['eventId']),
    tipo: _s(json['tipo']),
    estado: _s(json['estado']),
    intentos: _i(json['intentos']),
    proximoIntento: json['proximoIntento'] as String?,
    ultimoCodigo: (json['ultimoCodigo'] as num?)?.toInt(),
    ultimoError: json['ultimoError'] as String?,
    creadaEn: json['creadaEn'] as String?,
    entregadaEn: json['entregadaEn'] as String?,
    pnr: json['pnr'] as String?,
    partnerOrderId: json['partnerOrderId'] as String?,
  );

  final String deliveryId;
  final String suscripcionId;
  final String? owner;
  final String? url;
  final String eventId;
  final String tipo;
  final String estado;
  final int intentos;
  final String? proximoIntento;
  final int? ultimoCodigo;
  final String? ultimoError;
  final String? creadaEn;
  final String? entregadaEn;
  final String? pnr;
  final String? partnerOrderId;
}

class WebhookEntregasPagina {
  const WebhookEntregasPagina({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limite,
  });

  factory WebhookEntregasPagina.fromJson(Map<String, dynamic> json) =>
      WebhookEntregasPagina(
        items: _list(json['items'], WebhookEntrega.fromJson),
        total: _i(json['total']),
        pagina: _i(json['pagina']) == 0 ? 1 : _i(json['pagina']),
        limite: _i(json['limite']) == 0 ? 20 : _i(json['limite']),
      );

  final List<WebhookEntrega> items;
  final int total;
  final int pagina;
  final int limite;

  int get totalPaginas => total <= 0 ? 1 : (total / limite).ceil();
}

class ReintentoEntrega {
  const ReintentoEntrega({required this.deliveryId, required this.mensaje});

  factory ReintentoEntrega.fromJson(Map<String, dynamic> json) =>
      ReintentoEntrega(
        deliveryId: _s(json['deliveryId']),
        mensaje: _s(json['mensaje'], 'La entrega volvió a la cola.'),
      );

  final String deliveryId;
  final String mensaje;
}

// ---------------------------------------------------------------------------
// Observabilidad
// ---------------------------------------------------------------------------

/// Estado -> cantidad y total de un grupo del resumen.
class ObsConteo {
  const ObsConteo({this.total = 0, this.porEstado = const {}});

  factory ObsConteo.fromJson(Object? json) => json is Map<String, dynamic>
      ? ObsConteo(
          total: _i(json['total']),
          porEstado: _counts(json['porEstado']),
        )
      : const ObsConteo();

  final int total;
  final Map<String, int> porEstado;
}

class ObsIngreso {
  const ObsIngreso({
    required this.moneda,
    required this.monto,
    required this.ordenes,
  });

  factory ObsIngreso.fromJson(Map<String, dynamic> json) => ObsIngreso(
    moneda: _s(json['moneda'], 'USD'),
    monto: _s(json['monto'], '0.00'),
    ordenes: _i(json['ordenes']),
  );

  final String moneda;
  final String monto;
  final int ordenes;
}

class ObsCambioAuditado {
  const ObsCambioAuditado({
    required this.id,
    required this.entidad,
    required this.entidadId,
    required this.accion,
    required this.creadoEn,
  });

  factory ObsCambioAuditado.fromJson(Map<String, dynamic> json) =>
      ObsCambioAuditado(
        id: _s(json['id']),
        entidad: _s(json['entidad']),
        entidadId: _s(json['entidadId']),
        accion: _s(json['accion']),
        creadoEn: _s(json['creadoEn']),
      );

  final String id;
  final String entidad;
  final String entidadId;
  final String accion;
  final String creadoEn;
}

/// `GET /admin/observabilidad/resumen`: agregados de la base de datos.
class ObservabilidadResumen {
  const ObservabilidadResumen({
    required this.ventana,
    required this.generadoEn,
    required this.ordenes,
    required this.ingresos,
    required this.pagos,
    required this.ofertas,
    required this.notificaciones,
    required this.rechazoDePago,
    required this.antifraude,
    required this.compensacion,
    required this.notificacionesFallidas,
    required this.capturaPendiente,
    required this.anulacionPendiente,
    required this.autorizadoSinCaptura,
    required this.emitidasSinConfirmacion,
    required this.holds,
    required this.holdsVencidosSinLiberar,
    required this.vuelosFuturos,
    required this.asientosLibres,
    required this.capacidad,
    required this.ocupacion,
    required this.idempotenciaEnCurso,
    required this.idempotenciaError5xx,
    required this.auditoriaReciente,
  });

  factory ObservabilidadResumen.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> m(String k) =>
        json[k] is Map<String, dynamic> ? json[k] as Map<String, dynamic> : {};
    double? rate(Object? v) => (v as num?)?.toDouble();
    final tasas = m('tasas');
    final pend = m('pendientes');
    final inv = m('inventario');
    final idem = m('idempotencia');
    final holds = m('holds');
    return ObservabilidadResumen(
      ventana: _s(json['ventana'], '24h'),
      generadoEn: _s(json['generadoEn']),
      ordenes: ObsConteo.fromJson(json['ordenes']),
      ingresos: _list(json['ingresos'], ObsIngreso.fromJson),
      pagos: ObsConteo.fromJson(json['pagos']),
      ofertas: ObsConteo.fromJson(json['ofertas']),
      notificaciones: ObsConteo.fromJson(json['notificaciones']),
      rechazoDePago: rate(tasas['rechazoDePago']),
      antifraude: rate(tasas['antifraude']),
      compensacion: rate(tasas['compensacion']),
      notificacionesFallidas: rate(tasas['notificacionesFallidas']),
      capturaPendiente: _i(pend['capturaPendiente']),
      anulacionPendiente: _i(pend['anulacionPendiente']),
      autorizadoSinCaptura: _i(pend['autorizadoSinCaptura']),
      emitidasSinConfirmacion: _i(pend['emitidasSinConfirmacion']),
      holds: ObsConteo(
        total: _i(holds['total']),
        porEstado: _counts(holds['porEstado']),
      ),
      holdsVencidosSinLiberar: _i(holds['vencidosSinLiberar']),
      vuelosFuturos: _i(inv['vuelosFuturos']),
      asientosLibres: _i(inv['asientosLibres']),
      capacidad: _i(inv['capacidad']),
      ocupacion: rate(inv['ocupacion']),
      idempotenciaEnCurso: _i(idem['enCurso']),
      idempotenciaError5xx: _i(idem['respuestasConError5xx']),
      auditoriaReciente: _list(
        json['auditoriaReciente'],
        ObsCambioAuditado.fromJson,
      ),
    );
  }

  final String ventana;
  final String generadoEn;
  final ObsConteo ordenes;
  final List<ObsIngreso> ingresos;
  final ObsConteo pagos;
  final ObsConteo ofertas;
  final ObsConteo notificaciones;
  final double? rechazoDePago;
  final double? antifraude;
  final double? compensacion;
  final double? notificacionesFallidas;
  final int capturaPendiente;
  final int anulacionPendiente;
  final int autorizadoSinCaptura;
  final int emitidasSinConfirmacion;
  final ObsConteo holds;
  final int holdsVencidosSinLiberar;
  final int vuelosFuturos;
  final int asientosLibres;
  final int capacidad;
  final double? ocupacion;
  final int idempotenciaEnCurso;
  final int idempotenciaError5xx;
  final List<ObsCambioAuditado> auditoriaReciente;

  /// Cuántas cosas piden mirar algo (lo que cuenta la insignia del título).
  int get porRevisar =>
      capturaPendiente +
      anulacionPendiente +
      autorizadoSinCaptura +
      emitidasSinConfirmacion +
      holdsVencidosSinLiberar;
}

class RuntimeRuta {
  const RuntimeRuta({
    required this.route,
    required this.count,
    required this.clientErrors,
    required this.serverErrors,
    required this.avgMs,
    required this.maxMs,
  });

  factory RuntimeRuta.fromJson(Map<String, dynamic> json) => RuntimeRuta(
    route: _s(json['route']),
    count: _i(json['count']),
    clientErrors: _i(json['clientErrors']),
    serverErrors: _i(json['serverErrors']),
    avgMs: _i(json['avgMs']),
    maxMs: _i(json['maxMs']),
  );

  final String route;
  final int count;
  final int clientErrors;
  final int serverErrors;
  final int avgMs;
  final int maxMs;
}

class RuntimeJob {
  const RuntimeJob({
    required this.runs,
    required this.failures,
    this.lastRunAt,
    this.lastDurationMs,
    this.lastError,
  });

  factory RuntimeJob.fromJson(Map<String, dynamic> json) => RuntimeJob(
    runs: _i(json['runs']),
    failures: _i(json['failures']),
    lastRunAt: json['lastRunAt'] as String?,
    lastDurationMs: (json['lastDurationMs'] as num?)?.toInt(),
    lastError: json['lastError'] as String?,
  );

  final int runs;
  final int failures;
  final String? lastRunAt;
  final int? lastDurationMs;
  final String? lastError;
}

class IntegracionWebhookBooking {
  const IntegracionWebhookBooking({
    required this.estado,
    this.owner,
    this.destino,
    this.suscripcionId,
    this.detalle,
    this.updatedAt,
  });

  factory IntegracionWebhookBooking.fromJson(Map<String, dynamic> json) =>
      IntegracionWebhookBooking(
        estado: _s(json['estado']),
        owner: json['owner'] as String?,
        destino: json['destino'] as String?,
        suscripcionId: json['suscripcionId'] as String?,
        detalle: json['detalle'] as String?,
        updatedAt: json['updatedAt'] as String?,
      );

  final String estado;
  final String? owner;
  final String? destino;
  final String? suscripcionId;
  final String? detalle;
  final String? updatedAt;
}

class RondaStock {
  const RondaStock({
    required this.en,
    required this.enviados,
    required this.rechazados,
    required this.fallidos,
    required this.sinIntentar,
    required this.total,
  });

  factory RondaStock.fromJson(Map<String, dynamic> json) => RondaStock(
    en: _s(json['en']),
    enviados: _i(json['enviados']),
    rechazados: _i(json['rechazados']),
    fallidos: _i(json['fallidos']),
    sinIntentar: _i(json['sinIntentar']),
    total: _i(json['total']),
  );

  final String en;
  final int enviados;
  final int rechazados;
  final int fallidos;
  final int sinIntentar;
  final int total;
}

class IntegracionStockBooking {
  const IntegracionStockBooking({
    required this.modo,
    this.destino,
    this.serviceId,
    this.horizonteDias,
    this.ultimaRonda,
    this.ultimoRechazo,
    this.ultimoError,
    this.vuelosEnviadosAlgunaVez,
    this.vuelosEnEspera,
  });

  factory IntegracionStockBooking.fromJson(Map<String, dynamic> json) {
    ({String en, String texto})? at(Object? v, String key) =>
        v is Map<String, dynamic> ? (en: _s(v['en']), texto: _s(v[key])) : null;
    return IntegracionStockBooking(
      modo: _s(json['modo']),
      destino: json['destino'] as String?,
      serviceId: json['serviceId'] as String?,
      horizonteDias: (json['horizonteDias'] as num?)?.toInt(),
      ultimaRonda: json['ultimaRonda'] is Map<String, dynamic>
          ? RondaStock.fromJson(json['ultimaRonda'] as Map<String, dynamic>)
          : null,
      ultimoRechazo: at(json['ultimoRechazo'], 'detalle'),
      ultimoError: at(json['ultimoError'], 'mensaje'),
      vuelosEnviadosAlgunaVez: (json['vuelosEnviadosAlgunaVez'] as num?)
          ?.toInt(),
      vuelosEnEspera: (json['vuelosEnEspera'] as num?)?.toInt(),
    );
  }

  final String modo;
  final String? destino;
  final String? serviceId;
  final int? horizonteDias;
  final RondaStock? ultimaRonda;
  final ({String en, String texto})? ultimoRechazo;
  final ({String en, String texto})? ultimoError;
  final int? vuelosEnviadosAlgunaVez;
  final int? vuelosEnEspera;
}

/// `GET /admin/observabilidad/runtime`: contadores del proceso. Parten de cero
/// en cada reinicio del servidor.
class ObservabilidadRuntime {
  const ObservabilidadRuntime({
    required this.uptimeSeconds,
    required this.requestsTotal,
    required this.clientErrors,
    required this.serverErrors,
    required this.rateLimited,
    required this.routes,
    required this.problemCodes,
    required this.events,
    required this.consumerFailures,
    required this.jobs,
    this.bookingWebhook,
    this.bookingStock,
  });

  factory ObservabilidadRuntime.fromJson(Map<String, dynamic> json) {
    final req = json['requests'] is Map<String, dynamic>
        ? json['requests'] as Map<String, dynamic>
        : <String, dynamic>{};
    final integ = json['integrations'] is Map<String, dynamic>
        ? json['integrations'] as Map<String, dynamic>
        : <String, dynamic>{};
    final jobs = json['jobs'] is Map<String, dynamic>
        ? json['jobs'] as Map<String, dynamic>
        : <String, dynamic>{};
    return ObservabilidadRuntime(
      uptimeSeconds: _i(json['uptimeSeconds']),
      requestsTotal: _i(req['total']),
      clientErrors: _i(req['clientErrors']),
      serverErrors: _i(req['serverErrors']),
      rateLimited: _i(json['rateLimited']),
      routes: _list(json['routes'], RuntimeRuta.fromJson),
      problemCodes: _counts(json['problemCodes']),
      events: _counts(json['events']),
      consumerFailures: _counts(json['consumerFailures']),
      jobs: {
        for (final e in jobs.entries)
          if (e.value is Map<String, dynamic>)
            e.key: RuntimeJob.fromJson(e.value as Map<String, dynamic>),
      },
      bookingWebhook: integ['booking-webhook'] is Map<String, dynamic>
          ? IntegracionWebhookBooking.fromJson(
              integ['booking-webhook'] as Map<String, dynamic>,
            )
          : null,
      bookingStock: integ['booking-stock'] is Map<String, dynamic>
          ? IntegracionStockBooking.fromJson(
              integ['booking-stock'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  final int uptimeSeconds;
  final int requestsTotal;
  final int clientErrors;
  final int serverErrors;
  final int rateLimited;
  final List<RuntimeRuta> routes;
  final Map<String, int> problemCodes;
  final Map<String, int> events;
  final Map<String, int> consumerFailures;
  final Map<String, RuntimeJob> jobs;
  final IntegracionWebhookBooking? bookingWebhook;
  final IntegracionStockBooking? bookingStock;
}
