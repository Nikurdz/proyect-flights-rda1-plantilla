import 'package:ram_alliance_app/core/api/models/oferta.dart';

/// Asientos elegidos: pasajero -> tramo (`trayectoId`) -> asiento ("12A").
typedef SeatSelections = Map<String, Map<String, String>>;

/// Quién tiene un asiento en un tramo, si alguien.
String? seatHolder(SeatSelections selections, String trayectoId, String seat) {
  for (final entry in selections.entries) {
    if (entry.value[trayectoId] == seat) return entry.key;
  }
  return null;
}

/// Elige un asiento para un pasajero en un tramo. Elegir el que ya tiene lo
/// libera; un asiento de otro pasajero se deja como está (el mapa lo muestra
/// tomado). Devuelve el **mismo** objeto si no hubo cambio.
SeatSelections toggleSeat(
  SeatSelections selections,
  String passengerId,
  String trayectoId,
  String seat,
) {
  final holder = seatHolder(selections, trayectoId, seat);
  if (holder != null && holder != passengerId) return selections;

  final mine = {...?selections[passengerId]};
  if (mine[trayectoId] == seat) {
    mine.remove(trayectoId);
  } else {
    mine[trayectoId] = seat;
  }
  final next = {...selections, passengerId: mine};
  if (mine.isEmpty) next.remove(passengerId);
  return next;
}

/// Quita de las elecciones de un tramo los asientos que el mapa ya no ofrece
/// (apartados u ocupados por otro cliente). Un asiento que el mapa no
/// menciona se conserva. Devuelve el **mismo** objeto si no se quitó nada.
({SeatSelections selections, List<String> removed}) dropUnavailable(
  SeatSelections selections,
  String trayectoId,
  MapaAsientos mapa,
) {
  final state = <String, SeatState>{
    for (final row in mapa.filas)
      for (final seat in row.seats) seat.seatNumber: seatStateOf(seat),
  };
  bool gone(String? seat) {
    final s = state[seat];
    return s == SeatState.held || s == SeatState.occupied;
  }

  final removed = <String>[];
  final next = <String, Map<String, String>>{};
  for (final entry in selections.entries) {
    final seat = entry.value[trayectoId];
    if (gone(seat)) {
      removed.add(seat!);
      final rest = {...entry.value}..remove(trayectoId);
      if (rest.isNotEmpty) next[entry.key] = rest;
    } else {
      next[entry.key] = entry.value;
    }
  }
  if (removed.isEmpty) return (selections: selections, removed: removed);
  return (selections: next, removed: removed);
}

/// Aviso cuando [dropUnavailable] quitó asientos.
String unavailableSeatsNotice(List<String> seats) {
  if (seats.length == 1) {
    return 'El asiento ${seats.first} ya no está disponible; elige otro.';
  }
  final head = seats.sublist(0, seats.length - 1).join(', ');
  return 'Los asientos $head y ${seats.last} ya no están disponibles; '
      'elige otros.';
}

/// Quién debe elegir ahora en un tramo: el primero sin asiento después del actual.
String nextWithoutSeat(
  SeatSelections selections,
  List<String> passengerIds,
  String trayectoId,
  String currentId,
) {
  final start = passengerIds.indexOf(currentId);
  for (var step = 1; step <= passengerIds.length; step++) {
    final candidate = passengerIds[(start + step) % passengerIds.length];
    if (selections[candidate]?[trayectoId] == null) return candidate;
  }
  return currentId;
}

/// Lo que recibe la API de un pasajero; `null` si no eligió asiento.
List<Map<String, String>>? toAsientosPayload(
  SeatSelections selections,
  String passengerId,
) {
  final mine = selections[passengerId];
  if (mine == null || mine.isEmpty) return null;
  return [
    for (final e in mine.entries) {'trayectoId': e.key, 'asiento': e.value},
  ];
}

/// Reconstruye las elecciones de una oferta guardada, para conservarlas al
/// volver al paso.
SeatSelections selectionsFromRegistered(List<PasajeroRegistrado>? pasajeros) {
  final out = <String, Map<String, String>>{};
  for (final p in pasajeros ?? const <PasajeroRegistrado>[]) {
    if (p.asientos.isEmpty) continue;
    out[p.id] = {for (final a in p.asientos) a.trayectoId: a.asiento};
  }
  return out;
}

const _traits = {
  'WINDOW': 'ventana',
  'AISLE': 'pasillo',
  'EXTRA_LEGROOM': 'más espacio para las piernas',
  'EMERGENCY_EXIT': 'salida de emergencia',
};

/// Descripción en español de las características de un asiento.
String seatTraits(List<String> characteristics) =>
    characteristics.map((c) => _traits[c]).whereType<String>().join(', ');

/// Estado visual de un asiento del mapa.
enum SeatState { free, extra, held, occupied }

/// `AVAILABLE`/`HELD`/`OCCUPIED` de la API; sin `status` (mapa del back office)
/// un asiento no disponible cuenta como ocupado.
SeatState seatStateOf(AsientoMapa seat) {
  if (seat.isAvailable) {
    final extra =
        seat.characteristics.contains('EXTRA_LEGROOM') ||
        seat.characteristics.contains('EMERGENCY_EXIT');
    return extra ? SeatState.extra : SeatState.free;
  }
  return seat.status == 'HELD' ? SeatState.held : SeatState.occupied;
}
