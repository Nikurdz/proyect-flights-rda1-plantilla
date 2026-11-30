import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/legal/legal_blocks.dart';
import 'package:ram_alliance_app/features/legal/legal_content.dart';
import 'package:ram_alliance_app/features/legal/legal_pdf.dart';
import 'package:ram_alliance_app/features/orders/presentation/print_service.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  test('parsea negrita, cursiva y enlaces', () {
    final spans = parseLegalText('A **b** y *c* [ir](/ayuda#x).');
    expect(spans.map((s) => s.text), ['A ', 'b', ' y ', 'c', ' ', 'ir', '.']);
    expect(spans[1].bold, isTrue);
    expect(spans[3].italic, isTrue);
    expect(spans[5].to, '/ayuda#x');
    expect(plainLegalText('A **b** [ir](/x)'), 'A b ir');
  });

  test('las cinco páginas tienen contenido y rutas únicas', () {
    expect(legalDocuments.map((d) => d.path).toSet(), hasLength(5));
    for (final d in legalDocuments) {
      expect(d.blocks, isNotEmpty);
    }
  });

  test('el PDF de cada página se genera', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final d in legalDocuments) {
      final bytes = await buildLegalPdf(d);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    }
  });

  for (final doc in legalDocuments) {
    testWidgets('${doc.path} se dibuja con su título', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: doc.path,
      );
      expect(find.text(doc.title), findsWidgets);
      expect(find.text('Versión $legalVersion'), findsOneWidget);
      expect(find.text('Imprimir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Imprimir entrega un PDF a la impresión del sistema', (
    tester,
  ) async {
    final printed = <String>[];
    await pumpApp(
      tester,
      api: (o) => jsonResponse({}, status: 404),
      location: '/terminos',
      overrides: [
        pdfPrinterProvider.overrideWithValue(
          (bytes, name) async => printed.add(name),
        ),
      ],
    );
    await tester.tap(find.text('Imprimir'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();
    expect(printed, ['Términos-de-uso-RAM-Alliance.pdf']);
  });

  testWidgets('la ayuda despliega una pregunta y salta a #cuenta', (
    tester,
  ) async {
    await pumpApp(
      tester,
      api: (o) => jsonResponse({}, status: 404),
      location: '/ayuda#cuenta',
      size: const Size(1280, 700),
    );
    const q = '¿Por qué me piden la fecha de nacimiento al crear la cuenta?';
    expect(find.text(q), findsOneWidget);
    final top = tester.getTopLeft(find.text('Mi cuenta').last).dy;
    expect(top, lessThan(500), reason: 'se desplazó a la sección');
    expect(find.textContaining('mayor de 18 años'), findsNothing);
    await tester.ensureVisible(find.text(q));
    await tester.tap(find.text(q));
    await tester.pumpAndSettle();
    expect(find.textContaining('mayor de 18 años'), findsOneWidget);
  });

  testWidgets('un enlace interno navega (Transparencia → Ayuda)', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      api: (o) => jsonResponse({}, status: 404),
      location: '/transparencia',
    );
    await tester.tap(find.text('Ayuda').first);
    await tester.pumpAndSettle();
    expect(currentLocation(container), '/ayuda');
  });

  testWidgets('404 sigue el diseño de React', (tester) async {
    await pumpApp(
      tester,
      api: (o) => jsonResponse({}, status: 404),
      location: '/no-existe',
    );
    expect(find.text('No encontramos esta página'), findsOneWidget);
    expect(find.text('Buscar vuelos'), findsWidgets);
    expect(find.text('Ir a Ayuda'), findsOneWidget);
  });
}
