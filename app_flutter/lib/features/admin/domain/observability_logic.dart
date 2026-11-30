/// Ayudas de presentación de la página de observabilidad. Portadas de
/// `frontend/src/lib/observability.ts` y de las tablas de estados de
/// `AdminObservabilityPage.tsx`.
library;

import 'dart:math' as math;

import 'package:intl/intl.dart';

enum Tone { success, warning, danger, secondary }

/// 0.0123 -> "1,2 %"; `null` (nada que dividir) -> "—".
String formatRate(double? rate) {
  if (rate == null) return '—';
  return '${NumberFormat('#,##0.#', 'es_EC').format(rate * 100)} %';
}

/// Color de una tasa donde menos es mejor; sin datos queda neutro.
Tone rateTone(double? rate, double warnAt, double dangerAt) {
  if (rate == null) return Tone.secondary;
  if (rate >= dangerAt) return Tone.danger;
  if (rate >= warnAt) return Tone.warning;
  return Tone.success;
}

/// Una cola pendiente está sana en cero.
Tone pendingTone(int count) => count == 0
    ? Tone.success
    : count < 10
    ? Tone.warning
    : Tone.danger;

/// 3725 -> "1 h 2 min"; muestra las dos unidades mayores.
String formatUptime(int seconds) {
  if (seconds < 60) return '$seconds s';
  final days = seconds ~/ 86400;
  final hours = (seconds % 86400) ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  if (days > 0) return '$days d $hours h';
  if (hours > 0) return '$hours h $minutes min';
  return '$minutes min';
}

/// Ancho (0-100) de una barra de [value] frente al mayor de su grupo; un valor
/// pequeño pero no nulo sigue visible.
int barPercent(num value, num max) =>
    max > 0 ? math.max(value > 0 ? 3 : 0, (value / max * 100).round()) : 0;

const _paymentStates = {
  'PENDIENTE': 'Pendiente',
  'AUTORIZADO': 'Autorizado',
  'CAPTURADO': 'Capturado',
  'CAPTURA_PENDIENTE': 'Captura pendiente',
  'RECHAZADO': 'Rechazado por el banco',
  'RECHAZADO_ANTIFRAUDE': 'Rechazado por antifraude',
  'ANULADO': 'Anulado',
  'ANULACION_PENDIENTE': 'Anulación pendiente',
};

const _offerStates = {
  'ABIERTA': 'Abierta',
  'EN_REVISION_PRECIO': 'En revisión de precio',
  'EN_PAGO': 'En pago',
  'PAGADA': 'Pagada',
  'VENCIDA': 'Vencida',
  'CANCELADA': 'Cancelada',
};

const _holdStates = {
  'HELD': 'Retenida',
  'CONSUMED': 'Convertida en reserva',
  'EXPIRED': 'Vencida',
  'RELEASED': 'Liberada',
};

const _notificationStates = {'ENVIADO': 'Enviada', 'FALLIDO': 'Fallida'};

String paymentStateLabel(String s) => _paymentStates[s] ?? s;
String offerStateLabel(String s) => _offerStates[s] ?? s;
String holdStateLabel(String s) => _holdStates[s] ?? s;
String notificationStateLabel(String s) => _notificationStates[s] ?? s;

/// Nombre de un proceso automático como lo informan las métricas.
String jobLabel(String name) => switch (name) {
  'reconciliacion' => 'Reconciliación de pagos y avisos',
  'holds-sweeper' => 'Liberación de reservas vencidas',
  'webhook-dispatcher' => 'Entrega de webhooks',
  'stock-push' => 'Push de stock a Booking',
  _ => name,
};

/// Estado de la suscripción de webhooks a Booking.
({String label, Tone tone}) webhookStateInfo(String estado) => switch (estado) {
  'SUSCRITO' => (label: 'Suscrito', tone: Tone.success),
  'SIN_CONFIGURAR' => (label: 'Sin configurar', tone: Tone.warning),
  'ERROR' => (label: 'Con error', tone: Tone.danger),
  _ => (label: estado, tone: Tone.secondary),
};

/// Modo del push de stock a Booking.
({String label, Tone tone}) stockModeInfo(String modo) => switch (modo) {
  'HTTP' => (label: 'Activo (por HTTP)', tone: Tone.success),
  'GRPC' => (label: 'Activo (por gRPC)', tone: Tone.success),
  'OFF' => (label: 'Desactivado', tone: Tone.warning),
  _ => (label: modo, tone: Tone.secondary),
};

/// Ventanas del resumen y su texto.
const observabilityWindows = {'24h': 'Últimas 24 h', '7d': 'Últimos 7 días'};

/// Cada cuánto se refresca cada parte de la página.
const runtimeRefresh = Duration(seconds: 3);
const resumenRefresh = Duration(seconds: 30);
const webhooksRefresh = Duration(seconds: 15);
const traceRefresh = Duration(seconds: 10);

/// Un nombre de ruta sin el prefijo de la versión (`/api/v1`).
String shortRoute(String route) => route.replaceFirst('/api/v1', '');
