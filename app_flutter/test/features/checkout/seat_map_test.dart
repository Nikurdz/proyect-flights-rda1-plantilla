import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_map.dart';

import '../../support/fakes.dart';

const _rows = [
  FilaAsientos(
    rowNumber: 1,
    seats: [
      AsientoMapa(
        seatNumber: '1A',
        status: 'AVAILABLE',
        characteristics: ['WINDOW', 'EXTRA_LEGROOM'],
      ),
      AsientoMapa(seatNumber: '1B', status: 'AVAILABLE'),
      AsientoMapa(seatNumber: '1C', isAvailable: false, status: 'OCCUPIED'),
      AsientoMapa(seatNumber: '1D', isAvailable: false, status: 'HELD'),
      AsientoMapa(seatNumber: '1E', status: 'AVAILABLE'),
    ],
  ),
];

Future<List<String>> _pump(
  WidgetTester tester, {
  Map<String, SeatPick> picks = const {},
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final tapped = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              SeatMap(filas: _rows, picks: picks, onSelect: tapped.add),
              const SeatLegend(),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tapped;
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('cada estado se anuncia con palabras, no solo con color', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(
      find.bySemanticsLabel(
        'Asiento 1A, libre, ventana, más espacio para las piernas',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Asiento 1B, libre'), findsOneWidget);
    expect(find.bySemanticsLabel('Asiento 1C, ocupado'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Asiento 1D, apartado por otro cliente'),
      findsOneWidget,
    );
    // La leyenda nombra cada estado, también «apartado».
    expect(find.text('Apartado'), findsOneWidget);
    expect(find.text('Ocupado'), findsOneWidget);
    expect(find.text('Libre'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('el asiento apartado lleva reloj y el ocupado, una cruz', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byIcon(LucideIcons.clock3), findsWidgets);
    // Una cruz en el asiento ocupado (y una en la leyenda).
    expect(find.text('×'), findsNWidgets(2));
  });

  testWidgets('solo se pueden tocar los asientos libres', (tester) async {
    final tapped = await _pump(tester);
    await tester.tap(find.byTooltip('1B')); // libre
    await tester.tap(find.byTooltip('1C')); // ocupado
    await tester.tap(find.byTooltip('1D · apartado por otro cliente'));
    await tester.pump();
    expect(tapped, ['1B']);
  });

  testWidgets('la elección propia y la de otro pasajero se distinguen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      picks: const {
        '1A': SeatPick(tag: '1', mine: true),
        '1B': SeatPick(tag: '2', mine: false),
      },
    );
    expect(
      find.bySemanticsLabel(RegExp('Asiento 1A, tu elección')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Asiento 1B, elegido \(pasajero 2\)')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('cabe en 320 px de ancho sin desbordarse', (tester) async {
    await _pump(tester, width: 320);
    expect(tester.takeException(), isNull);
    final box = tester.getSize(find.byType(SeatMap));
    expect(box.width, lessThanOrEqualTo(320));
  });
}
