import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/features/checkout/domain/seats.dart';

void main() {
  const leg = 'leg-1';
  const back = 'leg-2';

  test('elige, cambia y libera un asiento de un pasajero', () {
    var sel = toggleSeat({}, 'a1', leg, '12A');
    expect(sel, {
      'a1': {leg: '12A'},
    });
    sel = toggleSeat(sel, 'a1', leg, '12B'); // cambiar reemplaza
    expect(sel, {
      'a1': {leg: '12B'},
    });
    sel = toggleSeat(sel, 'a1', leg, '12B'); // el mismo otra vez lo libera
    expect(sel, isEmpty);
  });

  test('mantiene separadas las elecciones de cada tramo', () {
    var sel = toggleSeat({}, 'a1', leg, '3A');
    sel = toggleSeat(sel, 'a1', back, '4F');
    expect(sel['a1'], {leg: '3A', back: '4F'});
    expect(toAsientosPayload(sel, 'a1'), [
      {'trayectoId': leg, 'asiento': '3A'},
      {'trayectoId': back, 'asiento': '4F'},
    ]);
  });

  test('no deja tomar el asiento que ya tiene otro pasajero', () {
    final sel = toggleSeat({}, 'a1', leg, '5C');
    expect(identical(toggleSeat(sel, 'c1', leg, '5C'), sel), isTrue);
    expect(seatHolder(sel, leg, '5C'), 'a1');
    // El mismo número en otro tramo está libre.
    expect(seatHolder(sel, back, '5C'), isNull);
  });

  test('sin asiento no se envía nada', () {
    expect(toAsientosPayload({}, 'a1'), isNull);
  });

  test('pasa al siguiente pasajero que aún no tiene asiento', () {
    final ids = ['a1', 'a2', 'c1'];
    final sel = toggleSeat(toggleSeat({}, 'a1', leg, '1A'), 'a2', leg, '1B');
    expect(nextWithoutSeat(sel, ids, leg, 'a2'), 'c1');
    final all = toggleSeat(sel, 'c1', leg, '1C');
    expect(
      nextWithoutSeat(all, ids, leg, 'c1'),
      'c1',
    ); // todos tienen: se queda
  });

  test('reconstruye las elecciones de una oferta guardada', () {
    expect(
      selectionsFromRegistered(const [
        PasajeroRegistrado(
          id: 'a1',
          asientos: [AsientoElegido(trayectoId: leg, asiento: '9D')],
        ),
        PasajeroRegistrado(id: 'c1'),
      ]),
      {
        'a1': {leg: '9D'},
      },
    );
    expect(selectionsFromRegistered(null), isEmpty);
  });

  test('describe las características del asiento en español', () {
    expect(
      seatTraits(['WINDOW', 'EXTRA_LEGROOM']),
      'ventana, más espacio para las piernas',
    );
    expect(seatTraits([]), '');
  });

  group('asientos que dejan de estar disponibles', () {
    const mapa = MapaAsientos(
      trayectoId: leg,
      filas: [
        FilaAsientos(
          rowNumber: 12,
          seats: [
            AsientoMapa(seatNumber: '12A', isAvailable: false, status: 'HELD'),
            AsientoMapa(seatNumber: '12B', status: 'AVAILABLE'),
            AsientoMapa(
              seatNumber: '12C',
              isAvailable: false,
              status: 'OCCUPIED',
            ),
          ],
        ),
      ],
    );

    test('quita las elecciones del tramo que el mapa ya no ofrece', () {
      final sel = {
        'a1': {leg: '12A', back: '12A'},
        'a2': {leg: '12B'},
        'c1': {leg: '12C'},
      };
      final out = dropUnavailable(sel, leg, mapa);
      expect(out.removed, ['12A', '12C']);
      expect(out.selections, {
        'a1': {back: '12A'},
        'a2': {leg: '12B'},
      });
    });

    test(
      'devuelve el mismo objeto si todo sigue disponible o no se conoce',
      () {
        final sel = {
          'a1': {leg: '12B'},
          'a2': {leg: '30F'},
        };
        final out = dropUnavailable(sel, leg, mapa);
        expect(identical(out.selections, sel), isTrue);
        expect(out.removed, isEmpty);
      },
    );

    test('redacta el aviso para uno y para varios asientos', () {
      expect(
        unavailableSeatsNotice(['12A']),
        'El asiento 12A ya no está disponible; elige otro.',
      );
      expect(
        unavailableSeatsNotice(['12A', '12C']),
        'Los asientos 12A y 12C ya no están disponibles; elige otros.',
      );
    });
  });

  group('estado visual', () {
    AsientoMapa seat({
      bool available = true,
      String? status,
      List<String> traits = const [],
    }) => AsientoMapa(
      seatNumber: '1A',
      isAvailable: available,
      status: status,
      characteristics: traits,
    );

    test('libre, con espacio extra, apartado y ocupado', () {
      expect(seatStateOf(seat()), SeatState.free);
      expect(seatStateOf(seat(traits: ['EXTRA_LEGROOM'])), SeatState.extra);
      expect(seatStateOf(seat(traits: ['EMERGENCY_EXIT'])), SeatState.extra);
      expect(
        seatStateOf(seat(available: false, status: 'HELD')),
        SeatState.held,
      );
      expect(
        seatStateOf(seat(available: false, status: 'OCCUPIED')),
        SeatState.occupied,
      );
      // El mapa del back office no envía `status`.
      expect(seatStateOf(seat(available: false)), SeatState.occupied);
    });
  });
}
