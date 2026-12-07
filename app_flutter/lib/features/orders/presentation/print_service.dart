import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

/// Envía un PDF a la impresión del sistema (web, Android y Windows). Las
/// pruebas la sustituyen.
typedef PdfPrinter = Future<void> Function(Uint8List bytes, String name);

final pdfPrinterProvider = Provider<PdfPrinter>(
  (ref) =>
      (bytes, name) => Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: name,
        usePrinterSettings: true,
      ),
);
