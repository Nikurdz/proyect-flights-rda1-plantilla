import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_selector.dart';

import '../../support/fakes.dart';

const _oferta = OfertaView(
  ofertaId: 'oferta-1',
  estado: 'ABIERTA',
  trayectos: [
    TrayectoOferta(
      itinerarioId: 'tray-1',
      numeroVuelo: 'LA2402',
      origen: 'UIO',
      destino: 'GYE',
      salida: '2026-12-05T12:00:00.000Z',
      llegada: '2026-12-05T12:50:00.000Z',
    ),
  ],
);

MapaAsientos _mapa({required bool heldA}) => MapaAsientos(
  trayectoId: 'tray-1',
  filas: [
    FilaAsientos(
      rowNumber: 1,
      seats: [
        AsientoMapa(
          seatNumber: '1A',
          isAvailable: !heldA,
          status: heldA ? 'HELD' : 'AVAILABLE',
        ),
        const AsientoMapa(seatNumber: '1B', status: 'AVAILABLE'),
      ],
    ),
  ],
);

const _notice = 'El asiento 1A ya no está disponible; elige otro.';

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('refresca cada 5 s, quita el asiento tomado y avisa; un fallo '
      'del refresco deja el mapa a la vista', (tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var calls = 0;
    var selections = <String, Map<String, String>>{
      'p1': {'tray-1': '1A'},
    };
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapaAsientosProvider.overrideWith((ref, args) async {
            calls++;
            if (calls == 1) return _mapa(heldA: false);
            if (calls == 2) return _mapa(heldA: true);
            throw Exception('sin red');
          }),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: SeatSelector(
                  oferta: _oferta,
                  passengers: const [
                    SeatPassenger(id: 'p1', label: 'Pasajero 1'),
                  ],
                  value: selections,
                  onChanged: (v) => setState(() => selections = v),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(calls, 1);
    expect(find.byTooltip('1B'), findsOneWidget);
    expect(find.text(_notice), findsNothing);
    expect(selections['p1'], {'tray-1': '1A'});

    // Segundo mapa: 1A quedó apartado por otro cliente.
    await tester.pump(seatMapRefresh);
    await tester.pump();
    await tester.pump();
    expect(calls, 2);
    expect(selections, isEmpty);
    expect(find.text(_notice), findsOneWidget);

    // El tercer refresco falla: el mapa y el aviso siguen, sin error.
    await tester.pump(seatMapRefresh);
    await tester.pump();
    await tester.pump();
    expect(calls, 3);
    expect(find.byType(ProblemAlert), findsNothing);
    expect(find.byTooltip('1B'), findsOneWidget);
    expect(find.text(_notice), findsOneWidget);

    // Desmontar cancela el temporizador.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
