/// Ayudas de presentación del resumen del back office (puras, sin Flutter).
/// Portadas de `frontend/src/lib/dashboard.ts` y `lib/observability.ts`.
library;

import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/money/money.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart'
    show orderStatusLabel;

const _locale = 'es_EC';

/// Tono de un indicador: el color nunca va solo, siempre hay texto.
enum Tone { success, warning, danger, neutral }

/// Centavos enteros a "$12.34". Un valor no válido es «—».
String centsToUsd(num? minor) {
  if (minor == null || !minor.isFinite) return '—';
  return Money(minor.round()).format();
}

/// USD compacto para los ejes: 123456 centavos -> "$1.2 k".
String compactUsd(num minor) {
  final usd = minor / 100;
  if (usd.abs() >= 1000000) return '\$${(usd / 1000000).toStringAsFixed(1)} M';
  if (usd.abs() >= 1000) return '\$${(usd / 1000).toStringAsFixed(1)} k';
  return '\$${usd.round()}';
}

/// "2026-10-07" -> "07/10".
String shortDay(String iso) {
  final parts = iso.split('-');
  if (parts.length < 3 || parts[1].isEmpty || parts[2].isEmpty) return iso;
  return '${parts[2]}/${parts[1]}';
}

/// Entero con separador de miles de Ecuador ("1.799"); «—» si falta.
String formatInt(num? n) =>
    n == null ? '—' : NumberFormat.decimalPattern(_locale).format(n);

/// Redondea el máximo hacia arriba a un fin de eje «bonito» (1, 2, 5 x 10^n).
double niceMax(num value) {
  if (!(value > 0)) return 1;
  final exp = math.pow(10, (math.log(value) / math.ln10).floor()).toDouble();
  final f = value / exp;
  final nice = f <= 1
      ? 1
      : f <= 2
      ? 2
      : f <= 5
      ? 5
      : 10;
  return nice * exp;
}

/// Ocupación a partir de la cual una ruta se marca como llena.
const occupancyAlert = 0.9;

bool isFull(num occupancy) => occupancy >= occupancyAlert;

/// Un trozo de una dona.
class Slice {
  const Slice({required this.key, required this.label, required this.value});

  final String key;
  final String label;
  final int value;
}

/// Mapa de conteos a trozos: el mayor primero y sin ceros.
List<Slice> toSlices(Map<String, int>? counts, String Function(String) label) {
  final slices = [
    for (final e in (counts ?? const <String, int>{}).entries)
      if (e.value > 0) Slice(key: e.key, label: label(e.key), value: e.value),
  ]..sort((a, b) => b.value.compareTo(a.value));
  return slices;
}

List<Slice> orderSlices(Map<String, int>? c) => toSlices(c, orderStatusLabel);
List<Slice> paymentSlices(Map<String, int>? c) =>
    toSlices(c, paymentStateLabel);
List<Slice> passengerSlices(Map<String, int>? c) =>
    toSlices(c, passengerTypeLabel);

/// Verdadero si la ventana no tiene actividad de ventas.
bool isEmptyWindow({
  required int ordenesEmitidas,
  required Iterable<({int ordenes, int ofertas})> serie,
}) =>
    ordenesEmitidas == 0 &&
    serie.every((p) => p.ordenes == 0 && p.ofertas == 0);

/// Parte de un trozo: "37,5 %".
String sharePct(num value, num total) {
  if (total <= 0) return '0 %';
  final text = NumberFormat('#,##0.#', _locale).format(value / total * 100);
  return '$text %';
}

/// 0.0123 -> "1,2 %"; `null` (nada que dividir) -> «—».
String formatRate(double? rate) {
  if (rate == null) return '—';
  return '${NumberFormat('#,##0.#', _locale).format(rate * 100)} %';
}

/// Tono de una tasa donde menos es mejor; sin datos queda neutro.
Tone rateTone(double? rate, double warnAt, double dangerAt) {
  if (rate == null) return Tone.neutral;
  if (rate >= dangerAt) return Tone.danger;
  if (rate >= warnAt) return Tone.warning;
  return Tone.success;
}

const _paymentStates = <String, String>{
  'PENDIENTE': 'Pendiente',
  'AUTORIZADO': 'Autorizado',
  'CAPTURADO': 'Capturado',
  'CAPTURA_PENDIENTE': 'Captura pendiente',
  'RECHAZADO': 'Rechazado por el banco',
  'RECHAZADO_ANTIFRAUDE': 'Rechazado por antifraude',
  'ANULADO': 'Anulado',
  'ANULACION_PENDIENTE': 'Anulación pendiente',
};

/// Estado de un pago en español (el código si no se conoce).
String paymentStateLabel(String state) => _paymentStates[state] ?? state;
