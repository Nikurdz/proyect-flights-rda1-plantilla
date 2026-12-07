import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/reservas_logic.dart';

AdminReserva _booking(
  String id,
  String pnr,
  List<ReservaPasajero> pasajeros, {
  String status = 'CONFIRMED',
}) => AdminReserva(
  bookingId: id,
  pnr: pnr,
  status: status,
  total: const ReservaTotal(total: '10.00'),
  pasajeros: pasajeros,
  vuelos: const [
    ReservaVuelo(
      vueloId: 'v1',
      codigoVuelo: 'LA1',
      origen: 'UIO',
      destino: 'GYE',
      salida: '2026-12-01T10:00:00Z',
    ),
  ],
);

ReservaPasajero _pax(String traveller, {bool checkIn = false}) =>
    ReservaPasajero(
      passengerId: 'p-$traveller',
      travellerId: traveller,
      nombre: 'ANA',
      documento: '*******065',
      checkIn: checkIn,
      asientos: const [ReservaAsiento(vueloId: 'v1', asiento: '3C')],
    );

void main() {
  test('enmascara un documento que llegara completo', () {
    expect(maskDocument(''), '—');
    expect(maskDocument('1712345065'), '*******065');
    expect(maskDocument('ab'), '***');
    expect(maskDocument('*******065'), '*******065');
  });

  test('toReservasFilters descarta lo vacío y completa el documento', () {
    expect(toReservasFilters(const ReservasSearchForm()), isEmpty);
    final f = toReservasFilters(
      const ReservasSearchForm(
        pnr: ' abc123 ',
        canal: 'SOCIO',
        documento: '1712345065',
        nacionalidad: '',
        desde: '2026-11-01',
        hasta: 'basura',
      ),
    );
    expect(f, {
      'pnr': 'ABC123',
      'canal': 'SOCIO',
      'desde': '2026-11-01',
      'documento': '1712345065',
      'tipoDocumento': 'NATIONAL_ID',
      'nacionalidad': 'EC',
    });
  });

  test('detecta al mismo pasajero en varias reservas de la lista', () {
    final a = _booking('b1', 'AAA111', [_pax('t1'), _pax('t2')]);
    final b = _booking('b2', 'BBB222', [_pax('t1')]);
    final shared = sharedTravellers([a, b]);
    expect(shared, hasLength(1));
    expect(shared.single.pnrs, ['AAA111', 'BBB222']);
    expect(sharedIdsOf(a, shared), {'t1'});
    expect(sharedIdsOf(b, shared), {'t1'});
  });

  test('el estado del check-in es completo, parcial o pendiente', () {
    expect(checkInState(_booking('b', 'P', [])), CheckInState.pendiente);
    expect(
      checkInState(_booking('b', 'P', [_pax('1', checkIn: true), _pax('2')])),
      CheckInState.parcial,
    );
    expect(
      checkInState(_booking('b', 'P', [_pax('1', checkIn: true)])),
      CheckInState.completo,
    );
  });

  test('importesOf cae al total si no hay desglose', () {
    final i = importesOf(_booking('b', 'P', []));
    expect(i.total, '10.00');
    expect(i.base, isNull);
  });

  test('textos de asientos y estados', () {
    final p = _pax('1');
    expect(seatsText(p, {'v1': 'LA1'}), 'LA1 · 3C');
    expect(seatsText(p, {}), 'Vuelo · 3C');
    expect(
      seatsText(const ReservaPasajero(passengerId: 'x'), {}),
      'Sin asiento',
    );
    expect(isCancelled(_booking('b', 'P', [], status: 'CANCELLED')), isTrue);
    expect(bookingStatusLabel('CONFIRMED'), 'Confirmada');
    expect(canalLabel('SOCIO'), 'Socio (Booking)');
    expect(documentTypeLabel('PASSPORT'), 'Pasaporte');
  });
}
