import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/checkout/presentation/section_header.dart';
import 'package:ram_alliance_app/features/search/presentation/search_form.dart';

import '../support/fakes.dart';
import '../support/pump_host.dart';

const _title = 'A nombre de quién va la factura';
const _subtitle = 'Te enviaremos la factura electrónica con estos datos.';

Future<void> _pumpHeader(WidgetTester tester, double width) => pumpHost(
  tester,
  SectionHeader(
    icon: LucideIcons.building2,
    title: _title,
    subtitle: _subtitle,
    trailing: ElevatedButton(
      onPressed: () {},
      child: const Text('Usar datos del pasajero 1'),
    ),
  ),
  api: (o) => jsonResponse(const <String, Object?>{}),
  size: Size(width, 800),
);

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('cabecera estrecha: la acción baja bajo el título', (
    tester,
  ) async {
    await _pumpHeader(tester, 360);
    final title = tester.getRect(find.text(_title));
    final button = tester.getRect(find.text('Usar datos del pasajero 1'));
    expect(button.top, greaterThanOrEqualTo(title.bottom));
    // El título conserva casi todo el ancho (no se parte letra a letra).
    expect(title.width, greaterThan(180));
    expect(tester.getRect(find.text(_subtitle)).bottom, lessThan(button.top));
  });

  testWidgets('cabecera ancha: la acción sigue a la derecha', (tester) async {
    await _pumpHeader(tester, 900);
    final title = tester.getRect(find.text(_title));
    final button = tester.getRect(find.text('Usar datos del pasajero 1'));
    expect(button.left, greaterThan(title.right));
    expect(button.top, lessThan(title.bottom));
  });

  for (final width in [360.0, 1000.0]) {
    testWidgets('buscador en solo ida oculta «Vuelta» (${width.toInt()} px)', (
      tester,
    ) async {
      await pumpHost(
        tester,
        const SingleChildScrollView(child: SearchForm()),
        api: (o) => jsonResponse(const <Object?>[]),
        size: Size(width, 1600),
      );
      expect(find.byKey(const ValueKey('search-inbound')), findsOneWidget);
      await tester.tap(find.text('Solo ida'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('search-inbound')), findsNothing);
      expect(find.text('Vuelta'), findsNothing);
      expect(find.byKey(const ValueKey('search-outbound')), findsOneWidget);
      await tester.tap(find.text('Ida y vuelta'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('search-inbound')), findsOneWidget);
    });
  }
}
