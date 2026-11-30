/// Modelos de la trazabilidad (`ecommerce/admin/trazabilidad.*`): todo en UTC
/// (`…Z`); la pantalla lo muestra en hora de Ecuador.
library;

String _s(Object? v, [String fallback = '']) => v?.toString() ?? fallback;

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  for (final e in (v as List<dynamic>? ?? const []))
    if (e is Map<String, dynamic>) parse(e),
];

/// Un paso de una saga.
class TrazaPaso {
  const TrazaPaso({
    required this.secuencia,
    required this.nombre,
    required this.estado,
    this.detalle,
    this.duracionMs,
    this.en,
  });

  factory TrazaPaso.fromJson(Map<String, dynamic> json) => TrazaPaso(
    secuencia: (json['secuencia'] as num?)?.toInt() ?? 0,
    nombre: _s(json['nombre']),
    estado: _s(json['estado']),
    detalle: json['detalle'] as String?,
    duracionMs: (json['duracionMs'] as num?)?.toInt(),
    en: json['en'] as String?,
  );

  final int secuencia;
  final String nombre;
  final String estado;
  final String? detalle;
  final int? duracionMs;
  final String? en;
}

/// Una fila de la línea de tiempo: un evento, una saga o un cambio
/// administrativo.
class TrazaItem {
  const TrazaItem({
    required this.fuente,
    required this.id,
    required this.en,
    required this.tipo,
    required this.estado,
    this.correlationId,
    this.actorId,
    this.actorTipo,
    this.entidad,
    this.referencia,
    this.numero,
    this.origen,
    this.destino,
    this.resumen,
    this.pasos = const [],
  });

  factory TrazaItem.fromJson(Map<String, dynamic> json) => TrazaItem(
    fuente: _s(json['fuente']),
    id: _s(json['id']),
    en: _s(json['en']),
    correlationId: json['correlationId'] as String?,
    tipo: _s(json['tipo']),
    estado: _s(json['estado']),
    actorId: json['actorId'] as String?,
    actorTipo: json['actorTipo'] as String?,
    entidad: json['entidad'] as String?,
    referencia: json['referencia'] as String?,
    numero: json['numero'] as String?,
    origen: json['origen'] as String?,
    destino: json['destino'] as String?,
    resumen: json['resumen'] as String?,
    pasos: _list(json['pasos'], TrazaPaso.fromJson),
  );

  final String fuente;
  final String id;
  final String en;
  final String? correlationId;
  final String tipo;
  final String estado;
  final String? actorId;
  final String? actorTipo;
  final String? entidad;
  final String? referencia;
  final String? numero;
  final String? origen;
  final String? destino;
  final String? resumen;
  final List<TrazaPaso> pasos;

  bool get esSaga => fuente == 'saga';

  /// Clave única de la fila (el id solo se repite entre fuentes).
  String get key => '$fuente-$id';
}

/// Una página de la línea de tiempo; [siguiente] es el cursor `antes`.
class TrazaPagina {
  const TrazaPagina({required this.items, this.siguiente});

  factory TrazaPagina.fromJson(Map<String, dynamic> json) => TrazaPagina(
    items: _list(json['items'], TrazaItem.fromJson),
    siguiente: json['siguiente'] as String?,
  );

  final List<TrazaItem> items;
  final String? siguiente;
}

/// Un componente del diagrama (`cliente`, `servicio` o `externo`).
class TrazaNodo {
  const TrazaNodo({required this.id, required this.etiqueta, this.tipo = ''});

  factory TrazaNodo.fromJson(Map<String, dynamic> json) => TrazaNodo(
    id: _s(json['id']),
    etiqueta: _s(json['etiqueta']),
    tipo: _s(json['tipo']),
  );

  final String id;
  final String etiqueta;
  final String tipo;
}

/// Una flecha numerada de un flujo.
class TrazaArista {
  const TrazaArista({
    required this.orden,
    required this.desde,
    required this.hasta,
    required this.etiqueta,
    required this.fuente,
    required this.estado,
    this.ms,
    this.en,
    this.correlationId,
  });

  factory TrazaArista.fromJson(Map<String, dynamic> json) => TrazaArista(
    orden: (json['orden'] as num?)?.toInt() ?? 0,
    desde: _s(json['desde']),
    hasta: _s(json['hasta']),
    etiqueta: _s(json['etiqueta']),
    fuente: _s(json['fuente']),
    estado: _s(json['estado']),
    ms: (json['ms'] as num?)?.toInt(),
    en: json['en'] as String?,
    correlationId: json['correlationId'] as String?,
  );

  final int orden;
  final String desde;
  final String hasta;
  final String etiqueta;
  final String fuente;
  final String estado;
  final int? ms;
  final String? en;
  final String? correlationId;
}

class TrazaFlujo {
  const TrazaFlujo({
    required this.nodos,
    required this.aristas,
    required this.correlaciones,
    required this.truncado,
  });

  factory TrazaFlujo.fromJson(Map<String, dynamic> json) => TrazaFlujo(
    nodos: _list(json['nodos'], TrazaNodo.fromJson),
    aristas: _list(json['aristas'], TrazaArista.fromJson),
    correlaciones: [
      for (final c in (json['correlaciones'] as List<dynamic>? ?? const []))
        _s(c),
    ],
    truncado: json['truncado'] == true,
  );

  final List<TrazaNodo> nodos;
  final List<TrazaArista> aristas;
  final List<String> correlaciones;
  final bool truncado;
}

/// Un enlace del mapa general: cuántas llamadas hubo y cuántas con error.
class TrazaEnlace {
  const TrazaEnlace({
    required this.desde,
    required this.hasta,
    required this.total,
    required this.errores,
  });

  factory TrazaEnlace.fromJson(Map<String, dynamic> json) => TrazaEnlace(
    desde: _s(json['desde']),
    hasta: _s(json['hasta']),
    total: (json['total'] as num?)?.toInt() ?? 0,
    errores: (json['errores'] as num?)?.toInt() ?? 0,
  );

  final String desde;
  final String hasta;
  final int total;
  final int errores;
}

class TrazaMapa {
  const TrazaMapa({required this.nodos, required this.enlaces});

  factory TrazaMapa.fromJson(Map<String, dynamic> json) => TrazaMapa(
    nodos: _list(json['nodos'], TrazaNodo.fromJson),
    enlaces: _list(json['enlaces'], TrazaEnlace.fromJson),
  );

  final List<TrazaNodo> nodos;
  final List<TrazaEnlace> enlaces;
}
