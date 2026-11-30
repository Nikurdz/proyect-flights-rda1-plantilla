/// Validaciones de los formularios del back office (aeropuertos y vuelos).
/// Portadas de `frontend/src/features/admin/admin-schemas.ts`: mismos textos,
/// mismos límites. Cada función devuelve `campo -> mensaje` (vacío = válido).
library;

import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final _iata = RegExp(r'^[A-Z]{3}$');
final _flightCode = RegExp(r'^[A-Z0-9]{2}\d{1,4}$');
final _ianaShape = RegExp(r'^[A-Za-z_]+(/[A-Za-z0-9_+-]+)+$');
final _localDateTime = RegExp(r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})$');

/// Ecuador está en UTC-5 todo el año.
const _ecuadorOffset = Duration(hours: 5);

/// Verdadero si la base de datos de zonas horarias conoce [value]
/// (`America/Guayaquil`, `Pacific/Galapagos`, `UTC`).
bool isIanaZone(String value) {
  if (value == 'UTC') return true;
  if (!_ianaShape.hasMatch(value)) return false;
  if (tz.timeZoneDatabase.locations.isEmpty) tz_data.initializeTimeZones();
  return tz.timeZoneDatabase.locations.containsKey(value);
}

/// Un `AAAA-MM-DDTHH:mm` escrito en hora de Ecuador como instante UTC, o `null`
/// si no es una fecha y hora reales.
DateTime? ecuadorLocalToUtc(String value) {
  final m = _localDateTime.firstMatch(value);
  if (m == null) return null;
  final p = [for (var i = 1; i <= 5; i++) int.parse(m.group(i)!)];
  final local = DateTime.utc(p[0], p[1], p[2], p[3], p[4]);
  // Una fecha que no existe (31 de febrero) se desplaza: se rechaza.
  if (local.year != p[0] ||
      local.month != p[1] ||
      local.day != p[2] ||
      local.hour != p[3] ||
      local.minute != p[4]) {
    return null;
  }
  return local.add(_ecuadorOffset);
}

/// Verdadero si [value] (hora de Ecuador) es posterior a [now].
bool isFutureEcuador(String value, {DateTime? now}) {
  final at = ecuadorLocalToUtc(value);
  return at != null && at.isAfter((now ?? DateTime.now()).toUtc());
}

/// "120,50" -> 120.5.
double toNumber(String v) => double.parse(v.trim().replaceAll(',', '.'));

// ---------------------------------------------------------------------------
// Aeropuerto
// ---------------------------------------------------------------------------

class AirportDraft {
  const AirportDraft({
    this.iata = '',
    this.ciudad = '',
    this.nombre = '',
    this.pais = 'EC',
    this.paisNombre = 'Ecuador',
    this.zonaHoraria = 'America/Guayaquil',
  });

  final String iata;
  final String ciudad;
  final String nombre;
  final String pais;
  final String paisNombre;
  final String zonaHoraria;

  /// Los datos como se envían: recortados y con los códigos en mayúsculas.
  AirportDraft get normalized => AirportDraft(
    iata: iata.trim().toUpperCase(),
    ciudad: ciudad.trim(),
    nombre: nombre.trim(),
    pais: pais.trim().toUpperCase(),
    paisNombre: paisNombre.trim(),
    zonaHoraria: zonaHoraria.trim(),
  );
}

Map<String, String> validateAirport(AirportDraft draft) {
  final d = draft.normalized;
  final e = <String, String>{};
  if (!_iata.hasMatch(d.iata)) {
    e['iata'] = 'El código IATA son exactamente 3 letras, por ejemplo LOH.';
  }
  if (d.ciudad.isEmpty) {
    e['ciudad'] = 'Ingresa la ciudad.';
  } else if (d.ciudad.length > 100) {
    e['ciudad'] = 'Usa como máximo 100 caracteres.';
  }
  if (d.nombre.isEmpty) {
    e['nombre'] = 'Ingresa el nombre del aeropuerto.';
  } else if (d.nombre.length > 150) {
    e['nombre'] = 'Usa como máximo 150 caracteres.';
  }
  if (!RegExp(r'^[A-Z]{2}$').hasMatch(d.pais)) {
    e['pais'] = 'El país son 2 letras (ISO), por ejemplo EC.';
  }
  if (d.paisNombre.isEmpty) {
    e['paisNombre'] = 'Ingresa el nombre del país.';
  } else if (d.paisNombre.length > 100) {
    e['paisNombre'] = 'Usa como máximo 100 caracteres.';
  }
  if (d.zonaHoraria.isEmpty) {
    e['zonaHoraria'] = 'Ingresa la zona horaria.';
  } else if (d.zonaHoraria.length > 50) {
    e['zonaHoraria'] = 'Usa como máximo 50 caracteres.';
  } else if (!isIanaZone(d.zonaHoraria)) {
    e['zonaHoraria'] =
        'No es una zona IANA válida, por ejemplo America/Guayaquil.';
  }
  return e;
}

// ---------------------------------------------------------------------------
// Vuelo
// ---------------------------------------------------------------------------

String? _priceError(String raw) {
  final v = raw.trim();
  if (v.isEmpty) return 'Ingresa el precio.';
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(v)) {
    return 'Usa un número con hasta 2 decimales.';
  }
  if (!(toNumber(v) > 0)) return 'El precio debe ser mayor que cero.';
  return null;
}

String? _minutesError(String raw) {
  final v = raw.trim();
  if (v.isEmpty) return 'Ingresa la duración.';
  if (!RegExp(r'^\d+$').hasMatch(v)) return 'Usa un número entero de minutos.';
  final n = int.parse(v);
  if (n < 20 || n > 1500) {
    return 'La duración debe estar entre 20 y 1500 minutos.';
  }
  return null;
}

String? _capacityError(String raw, {required bool allowEmpty}) {
  final v = raw.trim();
  if (v.isEmpty && allowEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(v)) return 'Usa un número entero.';
  final n = int.parse(v);
  if (n < 1 || n > 400) {
    return 'La capacidad debe estar entre 1 y 400 asientos.';
  }
  return null;
}

String? _airlineError(String raw) {
  final v = raw.trim();
  if (v.length < 2) return 'Ingresa la aerolínea (mínimo 2 letras).';
  if (v.length > 150) return 'Es demasiado largo.';
  return null;
}

class NewFlightDraft {
  const NewFlightDraft({
    this.codigoVuelo = '',
    this.aerolinea = '',
    this.origen = '',
    this.destino = '',
    this.salida = '',
    this.duracionMinutos = '',
    this.precioBaseUsd = '',
    this.capacidad = '180',
  });

  final String codigoVuelo;
  final String aerolinea;
  final String origen;
  final String destino;

  /// `AAAA-MM-DDTHH:mm` en hora de Ecuador.
  final String salida;
  final String duracionMinutos;
  final String precioBaseUsd;
  final String capacidad;
}

Map<String, String> validateNewFlight(NewFlightDraft d, {DateTime? now}) {
  final e = <String, String>{};
  final code = d.codigoVuelo.trim().toUpperCase();
  if (!_flightCode.hasMatch(code)) {
    e['codigoVuelo'] =
        'Usa 2 letras o dígitos y de 1 a 4 números, por ejemplo LA900.';
  }
  final airline = _airlineError(d.aerolinea);
  if (airline != null) e['aerolinea'] = airline;
  final origin = d.origen.trim().toUpperCase();
  final destination = d.destino.trim().toUpperCase();
  if (!_iata.hasMatch(origin)) e['origen'] = 'Elige el aeropuerto de origen.';
  if (!_iata.hasMatch(destination)) {
    e['destino'] = 'Elige el aeropuerto de destino.';
  } else if (origin.isNotEmpty && origin == destination) {
    e['destino'] = 'El destino debe ser distinto del origen.';
  }
  if (d.salida.isEmpty) {
    e['salida'] = 'Ingresa la fecha y hora de salida.';
  } else if (!isFutureEcuador(d.salida, now: now)) {
    e['salida'] = 'La salida debe ser una fecha y hora futuras.';
  }
  final minutes = _minutesError(d.duracionMinutos);
  if (minutes != null) e['duracionMinutos'] = minutes;
  final price = _priceError(d.precioBaseUsd);
  if (price != null) e['precioBaseUsd'] = price;
  final capacity = _capacityError(d.capacidad, allowEmpty: true);
  if (capacity != null) e['capacidad'] = capacity;
  return e;
}

class EditFlightDraft {
  const EditFlightDraft({
    this.aerolinea = '',
    this.precioBaseUsd = '',
    this.duracionMinutos = '',
    this.capacidadTotal = '',
  });

  final String aerolinea;
  final String precioBaseUsd;
  final String duracionMinutos;
  final String capacidadTotal;
}

Map<String, String> validateEditFlight(EditFlightDraft d) {
  final e = <String, String>{};
  final airline = _airlineError(d.aerolinea);
  if (airline != null) e['aerolinea'] = airline;
  final price = _priceError(d.precioBaseUsd);
  if (price != null) e['precioBaseUsd'] = price;
  final minutes = _minutesError(d.duracionMinutos);
  if (minutes != null) e['duracionMinutos'] = minutes;
  final capacity = _capacityError(d.capacidadTotal, allowEmpty: false);
  if (capacity != null) e['capacidadTotal'] = capacity;
  return e;
}

Map<String, String> validateReschedule({
  required String nuevaSalida,
  String motivo = '',
  DateTime? now,
}) {
  final e = <String, String>{};
  if (nuevaSalida.isEmpty) {
    e['nuevaSalida'] = 'Ingresa la nueva fecha y hora de salida.';
  } else if (!isFutureEcuador(nuevaSalida, now: now)) {
    e['nuevaSalida'] = 'La nueva salida debe ser futura.';
  }
  if (motivo.trim().length > 300) {
    e['motivo'] = 'Usa como máximo 300 caracteres.';
  }
  return e;
}

/// Estados operativos de un vuelo (`FLIGHT_STATUSES`).
const flightStatuses = [
  'SCHEDULED',
  'BOARDING',
  'DEPARTED',
  'DELAYED',
  'ARRIVED',
  'CANCELLED',
  'DIVERTED',
];

const flightStatusLabels = <String, String>{
  'SCHEDULED': 'Programado',
  'BOARDING': 'Embarcando',
  'DEPARTED': 'Despegó',
  'DELAYED': 'Retrasado',
  'ARRIVED': 'Llegó',
  'CANCELLED': 'Cancelado',
  'DIVERTED': 'Desviado',
};

Map<String, String> validateFlightStatus({
  required String status,
  String estimatedDepartureAt = '',
  String departureGate = '',
  String reason = '',
}) {
  final e = <String, String>{};
  if (!flightStatuses.contains(status)) e['status'] = 'Elige el estado.';
  if (status == 'DELAYED' && estimatedDepartureAt.isEmpty) {
    e['estimatedDepartureAt'] =
        'Un vuelo retrasado necesita la salida estimada.';
  } else if (estimatedDepartureAt.isNotEmpty &&
      ecuadorLocalToUtc(estimatedDepartureAt) == null) {
    e['estimatedDepartureAt'] = 'Ingresa una fecha y hora válidas.';
  }
  if (departureGate.trim().length > 10) {
    e['departureGate'] = 'Usa como máximo 10 caracteres.';
  }
  final r = reason.trim();
  if (r.isNotEmpty && (r.length < 3 || r.length > 300)) {
    e['reason'] = 'El motivo debe tener entre 3 y 300 caracteres.';
  }
  return e;
}
