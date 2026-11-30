import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ram_alliance_app/features/legal/legal_blocks.dart';

/// Nombre del archivo al imprimir una página legal.
String legalPdfName(LegalDocument doc) =>
    '${doc.title.replaceAll(' ', '-')}-RAM-Alliance.pdf';

Future<pw.ThemeData?> _theme() async {
  try {
    final data = await rootBundle.load(
      'assets/fonts/InstrumentSans-Variable.ttf',
    );
    final font = pw.Font.ttf(data);
    return pw.ThemeData.withFont(
      base: font,
      bold: font,
      italic: font,
      boldItalic: font,
    );
  } on Object {
    return null;
  }
}

/// Convierte una página legal en PDF para imprimirla o guardarla (el botón
/// «Imprimir»; en la web, el navegador no imprime la página de Flutter, que se
/// pinta en un lienzo). Los enlaces y el formato en línea se aplanan a texto.
Future<Uint8List> buildLegalPdf(LegalDocument doc) async {
  const ink = PdfColor.fromInt(0xFF0B0E14);
  const muted = PdfColor.fromInt(0xFF4F5868);
  const line = PdfColor.fromInt(0xFFE3E5EA);
  const goldSoft = PdfColor.fromInt(0xFFF6F0E1);

  pw.TextStyle style(double size, {bool bold = false, PdfColor color = ink}) =>
      pw.TextStyle(
        fontSize: size,
        color: color,
        lineSpacing: 2,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      );

  pw.Widget paragraph(String text, {double size = 10.5}) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Text(plainLegalText(text), style: style(size)),
  );

  final widgets = <pw.Widget>[
    pw.Text(doc.title, style: style(22, bold: true)),
    if (doc.intro != null) ...[
      pw.SizedBox(height: 4),
      pw.Text(doc.intro!, style: style(11, color: muted)),
    ],
    pw.SizedBox(height: 4),
    pw.Text(
      'RAM Alliance · Versión $legalVersion · Actualizado el $legalUpdated',
      style: style(9, color: muted),
    ),
    pw.Divider(color: line),
  ];

  for (final block in doc.blocks) {
    switch (block) {
      case LegalH2(:final text):
        widgets
          ..add(pw.SizedBox(height: 10))
          ..add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(text, style: style(14, bold: true)),
            ),
          );
      case LegalH3(:final text):
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4, bottom: 4),
            child: pw.Text(text, style: style(11.5, bold: true)),
          ),
        );
      case LegalP(:final text):
        widgets.add(paragraph(text));
      case LegalUl(:final items):
        for (final item in items) {
          widgets.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 10, bottom: 3),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('•  ', style: style(10.5)),
                  pw.Expanded(
                    child: pw.Text(plainLegalText(item), style: style(10.5)),
                  ),
                ],
              ),
            ),
          );
        }
      case LegalTable(:final headers, :final rows, :final flex):
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Table(
              border: pw.TableBorder.all(color: line),
              columnWidths: {
                for (var i = 0; i < headers.length; i++)
                  i: pw.FlexColumnWidth(
                    (i < flex.length ? flex[i] : 1).toDouble(),
                  ),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: goldSoft),
                  children: [
                    for (final h in headers)
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(h, style: style(9.5, bold: true)),
                      ),
                  ],
                ),
                for (final row in rows)
                  pw.TableRow(
                    children: [
                      for (final cell in row)
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                            plainLegalText(cell),
                            style: style(9.5),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      case LegalNotice():
        widgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.symmetric(vertical: 8),
            padding: const pw.EdgeInsets.all(8),
            color: goldSoft,
            child: pw.Text(
              '$prototypeNoticeLead$prototypeNoticeBody',
              style: style(10),
            ),
          ),
        );
      case LegalFaq(:final question, :final answer):
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(question, style: style(10.5, bold: true)),
                pw.SizedBox(height: 2),
                pw.Text(plainLegalText(answer), style: style(10.5)),
              ],
            ),
          ),
        );
      case LegalTopicNav():
        break;
    }
  }

  final pdf =
      pw.Document(
        title: '${doc.title} | RAM Alliance',
        author: 'RAM Alliance',
        theme: await _theme(),
      )..addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (_) => widgets,
        ),
      );
  return await pdf.save();
}
