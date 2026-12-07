/// Reglas de presentación de la trazabilidad: funciones puras. Portadas de
/// `frontend/src/lib/trazabilidad.ts`, `frontend/src/lib/auditoria.ts` y de
/// `toDrawEdges` de `TraceFlowGraph.tsx`.
library;

import 'package:flutter/foundation.dart' show immutable;
import 'package:intl/intl.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';

/// Tono de una insignia de estado (nunca solo color: lleva texto e icono).
enum AuditTone { success, warning, danger, neutral }

class EstadoTraza {
  const EstadoTraza(this.label, this.tone);

  final String label;
  final AuditTone tone;
}

const _estados = {
  'OK': EstadoTraza('OK', AuditTone.success),
  'COMPENSADA': EstadoTraza('Compensada', AuditTone.warning),
  'ERROR': EstadoTraza('Error', AuditTone.danger),
  'EN_CURSO': EstadoTraza('En curso', AuditTone.neutral),
};

EstadoTraza estadoTraza(String estado) =>
    _estados[estado] ?? EstadoTraza(estado, AuditTone.neutral);

const fuenteLabels = <String, String>{
  'evento': 'Evento',
  'saga': 'Saga',
  'admin': 'Administración',
};

String fuenteLabel(String fuente) => fuenteLabels[fuente] ?? fuente;

/// `0a1b2c3d-…` -> `0a1b2c3d-…`; un id corto se deja.
String abbreviateId(String? id, {int max = 10}) {
  if (id == null || id.isEmpty) return '';
  return id.length > max ? '${id.substring(0, max)}…' : id;
}

const _pasoEstados = {
  'OK': EstadoTraza('Correcto', AuditTone.success),
  'COMPLETADO': EstadoTraza('Correcto', AuditTone.success),
  'COMPLETADA': EstadoTraza('Correcto', AuditTone.success),
  'EJECUTADO': EstadoTraza('Correcto', AuditTone.success),
  'FALLIDO': EstadoTraza('Falló', AuditTone.danger),
  'FALLIDA': EstadoTraza('Falló', AuditTone.danger),
  'ERROR': EstadoTraza('Falló', AuditTone.danger),
  'COMPENSADO': EstadoTraza('Compensado', AuditTone.danger),
  'COMPENSADA': EstadoTraza('Compensado', AuditTone.danger),
  'OMITIDO': EstadoTraza('Omitido', AuditTone.neutral),
};

/// El estado de un paso de saga (sin distinguir mayúsculas); uno desconocido
/// se muestra tal cual.
EstadoTraza pasoEstado(String estado) =>
    _pasoEstados[estado.toUpperCase()] ??
    EstadoTraza(estado, AuditTone.neutral);

/// 850 -> "850 ms"; 12400 -> "12,4 s".
String formatDuration(num ms) {
  if (ms < 1000) return '${ms.round()} ms';
  final f = NumberFormat('#,##0.#', 'es_EC');
  return '${f.format(ms / 1000)} s';
}

/// La caja del id de solicitud: vacía = sin filtro; si no, recortada a 120.
String? cleanCorrelation(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed.length > 120 ? trimmed.substring(0, 120) : trimmed;
}

/// Lo que se escribe en el formulario de la línea de tiempo.
@immutable
class TrazaForm {
  const TrazaForm({
    this.numero = '',
    this.correlationId = '',
    this.actor = '',
    this.tipo = '',
    this.fuente = '',
    this.desde = '',
    this.hasta = '',
  });

  final String numero;
  final String correlationId;
  final String actor;
  final String tipo;
  final String fuente;
  final String desde;
  final String hasta;

  @override
  bool operator ==(Object other) =>
      other is TrazaForm &&
      other.numero == numero &&
      other.correlationId == correlationId &&
      other.actor == actor &&
      other.tipo == tipo &&
      other.fuente == fuente &&
      other.desde == desde &&
      other.hasta == hasta;

  @override
  int get hashCode =>
      Object.hash(numero, correlationId, actor, tipo, fuente, desde, hasta);

  TrazaForm copyWith({
    String? numero,
    String? correlationId,
    String? actor,
    String? tipo,
    String? fuente,
    String? desde,
    String? hasta,
  }) => TrazaForm(
    numero: numero ?? this.numero,
    correlationId: correlationId ?? this.correlationId,
    actor: actor ?? this.actor,
    tipo: tipo ?? this.tipo,
    fuente: fuente ?? this.fuente,
    desde: desde ?? this.desde,
    hasta: hasta ?? this.hasta,
  );
}

/// Los filtros que se envían: un campo en blanco no se manda (filtraría por
/// «nada»); los días de Ecuador van como AAAA-MM-DD.
Map<String, String> toTrazaFiltros(TrazaForm form) {
  String? clean(String v) {
    final t = v.trim();
    if (t.isEmpty) return null;
    return t.length > 120 ? t.substring(0, 120) : t;
  }

  final day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  return {
    'numero': ?clean(form.numero),
    'correlationId': ?clean(form.correlationId),
    'actor': ?clean(form.actor),
    'tipo': ?clean(form.tipo),
    if (form.fuente.isNotEmpty) 'fuente': form.fuente,
    if (day.hasMatch(form.desde)) 'desde': form.desde,
    if (day.hasMatch(form.hasta)) 'hasta': form.hasta,
  };
}

/// Una flecha para dibujar, venga de un flujo (pasos numerados) o del mapa
/// general (totales).
class DrawEdge {
  const DrawEdge({
    required this.key,
    required this.desde,
    required this.hasta,
    required this.etiqueta,
    required this.estado,
    this.orden,
    this.fuente,
    this.ms,
    this.en,
    this.correlationId,
    this.total,
    this.errores,
  });

  final String key;
  final int? orden;
  final String desde;
  final String hasta;
  final String etiqueta;
  final String estado;
  final String? fuente;
  final int? ms;
  final String? en;
  final String? correlationId;
  final int? total;
  final int? errores;

  /// El número que lleva la flecha: el paso, o el total del mapa.
  int? get numero => orden ?? total;
}

/// Las flechas de un flujo, en orden de paso.
List<DrawEdge> flowEdges(List<TrazaArista> aristas) {
  final sorted = [...aristas]..sort((a, b) => a.orden.compareTo(b.orden));
  return [
    for (final a in sorted)
      DrawEdge(
        key:
            '${a.correlationId ?? ''}|${a.orden}|${a.desde}|${a.hasta}|'
            '${a.etiqueta}|${a.en ?? ''}',
        orden: a.orden,
        desde: a.desde,
        hasta: a.hasta,
        etiqueta: a.etiqueta,
        estado: a.estado,
        fuente: a.fuente,
        ms: a.ms,
        en: a.en,
        correlationId: a.correlationId,
      ),
  ];
}

/// Las flechas del mapa general: una por enlace, roja si tuvo errores.
List<DrawEdge> mapEdges(List<TrazaEnlace> enlaces) => [
  for (final l in enlaces)
    DrawEdge(
      key: '${l.desde}|${l.hasta}',
      desde: l.desde,
      hasta: l.hasta,
      etiqueta:
          '${l.total} ${l.total == 1 ? 'llamada' : 'llamadas'}'
          '${l.errores > 0 ? ', ${l.errores} con error' : ''}',
      estado: l.errores > 0 ? 'ERROR' : 'OK',
      total: l.total,
      errores: l.errores,
    ),
];

/// Los nodos de la API más los que solo aparecen en una flecha (un id
/// desconocido se dibuja con su id como etiqueta).
List<TrazaNodo> nodesWithEdgeEnds(List<TrazaNodo> nodos, List<DrawEdge> edges) {
  final known = {for (final n in nodos) n.id};
  final extra = <TrazaNodo>[];
  for (final e in edges) {
    for (final id in [e.desde, e.hasta]) {
      if (known.add(id)) {
        extra.add(TrazaNodo(id: id, etiqueta: id, tipo: 'servicio'));
      }
    }
  }
  return [...nodos, ...extra];
}
