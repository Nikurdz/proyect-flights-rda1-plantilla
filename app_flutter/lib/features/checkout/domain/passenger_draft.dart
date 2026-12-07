import 'package:flutter/foundation.dart' show immutable;
import 'package:ram_alliance_app/features/checkout/domain/passenger_rules.dart';

/// Lo que se escribe de un pasajero en el formulario (antes de validar).
@immutable
class PassengerDraft {
  const PassengerDraft({
    required this.id,
    required this.tipo,
    this.nombres = '',
    this.apellidos = '',
    this.fechaNacimiento = '',
    this.genero = 'M',
    this.nacionalidad = 'EC',
    this.docTipo = 'NATIONAL_ID',
    this.docNumero = '',
    this.docVencimiento = '',
    this.numeroSocio = '',
    this.asociadoA,
  });

  /// Identificador que usa la API (`ADT-1`, `CHD-1`, `INF-1`…).
  final String id;
  final PassengerType tipo;
  final String nombres;
  final String apellidos;

  /// AAAA-MM-DD, o vacío si falta o está incompleta.
  final String fechaNacimiento;
  final String genero;
  final String nacionalidad;
  final String docTipo;
  final String docNumero;
  final String docVencimiento;
  final String numeroSocio;

  /// Solo infantes: el adulto que los lleva en brazos.
  final String? asociadoA;

  PassengerDraft copyWith({
    String? nombres,
    String? apellidos,
    String? fechaNacimiento,
    String? genero,
    String? nacionalidad,
    String? docTipo,
    String? docNumero,
    String? docVencimiento,
    String? numeroSocio,
    String? asociadoA,
  }) => PassengerDraft(
    id: id,
    tipo: tipo,
    nombres: nombres ?? this.nombres,
    apellidos: apellidos ?? this.apellidos,
    fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
    genero: genero ?? this.genero,
    nacionalidad: nacionalidad ?? this.nacionalidad,
    docTipo: docTipo ?? this.docTipo,
    docNumero: docNumero ?? this.docNumero,
    docVencimiento: docVencimiento ?? this.docVencimiento,
    numeroSocio: numeroSocio ?? this.numeroSocio,
    asociadoA: asociadoA ?? this.asociadoA,
  );

  /// Cuerpo de `PUT ofertas/{id}/pasajeros` para este pasajero. Los infantes
  /// no llevan asientos y solo ellos llevan `asociadoA`.
  Map<String, Object?> toJson({List<Map<String, String>>? asientos}) {
    final isInfant = tipo == PassengerType.infant;
    final socio = numeroSocio.trim();
    final venc = docVencimiento;
    return {
      'id': id,
      'tipo': tipo.code,
      'nombres': nombres.trim(),
      'apellidos': apellidos.trim(),
      'fechaNacimiento': fechaNacimiento,
      'genero': genero,
      'nacionalidad': nacionalidad,
      'documento': {
        'tipo': docTipo,
        'numero': docNumero.trim(),
        if (venc.isNotEmpty) 'vencimiento': venc,
      },
      if (isInfant && asociadoA != null) 'asociadoA': asociadoA,
      if (socio.isNotEmpty) 'numeroSocio': socio,
      if (!isInfant && asientos != null && asientos.isNotEmpty)
        'asientos': asientos,
    };
  }
}

/// Pasajeros por defecto de una oferta: adultos, jóvenes, niños y luego los
/// infantes, cada uno asociado a un adulto distinto.
List<PassengerDraft> defaultPassengers({
  required int adultos,
  required int jovenes,
  required int ninos,
  required int infantes,
}) {
  final adt = adultos < 1 ? 1 : adultos;
  return [
    for (var i = 1; i <= adt; i++)
      PassengerDraft(id: 'ADT-$i', tipo: PassengerType.adult),
    for (var i = 1; i <= jovenes; i++)
      PassengerDraft(id: 'YTH-$i', tipo: PassengerType.youth),
    for (var i = 1; i <= ninos; i++)
      PassengerDraft(id: 'CHD-$i', tipo: PassengerType.child),
    for (var i = 1; i <= infantes; i++)
      PassengerDraft(
        id: 'INF-$i',
        tipo: PassengerType.infant,
        asociadoA: 'ADT-${i < adt ? i : adt}',
      ),
  ];
}
