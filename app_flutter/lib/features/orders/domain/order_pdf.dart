import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart'
    show orderStatusLabel;
import 'package:ram_alliance_app/features/orders/domain/tickets.dart';

/// Nombre del archivo del comprobante.
String orderPdfName(OrdenView orden) => 'Comprobante-${orden.numeroOrden}.pdf';

/// Tipografía del comprobante: la de la marca (Instrument Sans, empaquetada),
/// que cubre todo el español. Si no se puede leer, el PDF usa Helvetica.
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

/// Arma el comprobante de la reserva en PDF: itinerario, pasajeros con su
/// billete, asientos y QR de verificación, y el total.
Future<Uint8List> buildOrderPdf(
  OrdenView orden, {
  String publicBase = '',
}) async {
  final doc = pw.Document(
    title: 'Comprobante de reserva ${orden.pnr ?? orden.numeroOrden}',
    author: 'RAM Alliance',
    theme: await _theme(),
  );
  const ink = PdfColor.fromInt(0xFF0B0E14);
  const muted = PdfColor.fromInt(0xFF4F5868);
  const line = PdfColor.fromInt(0xFFE3E5EA);
  const gold = PdfColor.fromInt(0xFF7A6532);

  pw.TextStyle style(double size, {bool bold = false, PdfColor color = ink}) =>
      pw.TextStyle(
        fontSize: size,
        color: color,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      );

  pw.Widget field(String label, String value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(label, style: style(9, color: muted)),
      pw.SizedBox(height: 2),
      pw.Text(value, style: style(12, bold: true)),
    ],
  );

  pw.Widget leg(ItinerarioOrden it, int index, int count) {
    final fromWhen =
        '${formatTime(it.salida)}  ${formatWeekdayDate(it.salida)}';
    final toWhen =
        '${formatTime(it.llegada)}  ${formatWeekdayDate(it.llegada)}';
    final minutes = DateTime.parse(it.llegada)
        .difference(DateTime.parse(it.salida))
        .inMinutes;
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: line),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(it.origen, style: style(22, bold: true)),
              pw.Text(fromWhen, style: style(10)),
            ],
          ),
          pw.Column(
            children: [
              pw.Text(
                '${count > 1 ? (index == 0 ? 'Ida' : 'Vuelta') : 'Vuelo'} '
                '${it.numeroVuelo}',
                style: style(10, bold: true),
              ),
              pw.Text(formatDuration(minutes), style: style(9, color: muted)),
              pw.Text(
                'Tarifa ${fareFamilyLabel(it.familia)}',
                style: style(9, color: muted),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(it.destino, style: style(22, bold: true)),
              pw.Text(toWhen, style: style(10)),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget passenger(PasajeroOrden p) {
    final seats = p.asientos
        .map((a) => '${a.numeroVuelo} ${a.asiento}')
        .join(', ');
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: line),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${p.nombres} ${p.apellidos}',
                  style: style(12, bold: true),
                ),
                pw.Text(
                  passengerTypeLabel(p.tipo),
                  style: style(9, color: muted),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Boleto electrónico: ${p.eTicket ?? 'Pendiente'}',
                  style: style(10),
                ),
                if (seats.isNotEmpty)
                  pw.Text('Asientos: $seats', style: style(10)),
              ],
            ),
          ),
          if (p.qr != null)
            pw.Column(
              children: [
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(
                    errorCorrectLevel: pw.BarcodeQRCorrectionLevel.medium,
                  ),
                  data: ticketVerificationUrl(p.qr!, base: publicBase),
                  width: 72,
                  height: 72,
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Escanea para verificar',
                  style: style(7, color: muted),
                ),
              ],
            ),
        ],
      ),
    );
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => [
        pw.Text('RAM Alliance', style: style(11, bold: true, color: gold)),
        pw.SizedBox(height: 4),
        pw.Text('Comprobante de reserva', style: style(22, bold: true)),
        pw.SizedBox(height: 4),
        pw.Text(
          'Guarda tu código de reserva. Con él y tu apellido puedes recuperar '
          'este comprobante cuando quieras.',
          style: style(10, color: muted),
        ),
        pw.SizedBox(height: 16),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            field('Código de reserva', orden.pnr ?? '-'),
            field('Número de orden', orden.numeroOrden),
            field('Estado', orderStatusLabel(orden.estado)),
            field('Total pagado', orden.total.formatted),
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Text('Itinerario', style: style(14, bold: true)),
        pw.SizedBox(height: 6),
        for (var i = 0; i < orden.itinerarios.length; i++)
          leg(orden.itinerarios[i], i, orden.itinerarios.length),
        pw.SizedBox(height: 10),
        pw.Text('Pasajeros y boletos', style: style(14, bold: true)),
        pw.SizedBox(height: 6),
        for (final p in orden.pasajeros) passenger(p),
        pw.SizedBox(height: 10),
        pw.Text(
          'Horas de Ecuador. Lleva tu documento de viaje original y vigente. '
          'Compra de prueba: no se cobró nada y estos boletos no sirven para '
          'volar.',
          style: style(9, color: muted),
        ),
      ],
    ),
  );
  final bytes = await doc.save();
  return bytes;
}
