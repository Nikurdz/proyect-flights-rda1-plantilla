import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/features/orders/domain/tickets.dart';

/// Origen público del sitio para los enlaces de los QR: `PUBLIC_WEB_URL` o,
/// si falta, el origen del navegador (solo web). En Android/Windows sin
/// `PUBLIC_WEB_URL` queda vacío y el QR lleva el código firmado.
final publicWebBaseProvider = Provider<String>((ref) {
  final configured = ref.watch(appConfigProvider).publicWebUrl;
  if (configured.isNotEmpty) return configured;
  return browserOrigin();
});

/// Origen de la página actual cuando la app corre en un navegador.
String browserOrigin() {
  final base = Uri.base;
  if (base.scheme == 'http' || base.scheme == 'https') {
    return base.origin;
  }
  return '';
}

/// El QR de un pasajero: al escanearlo abre la página pública que comprueba el
/// billete. Nivel de corrección M y fondo blanco puro (un QR necesita una zona
/// clara a su alrededor, también en el tema oscuro).
class TicketQr extends ConsumerWidget {
  const TicketQr({
    required this.code,
    this.size = 96,
    this.passengerName,
    super.key,
  });

  /// El texto firmado que da la API (`qr`).
  final String code;
  final double size;
  final String? passengerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final url = ticketVerificationUrl(
      code,
      base: ref.watch(publicWebBaseProvider),
    );
    final label =
        'Código QR del billete${passengerName != null ? ' de $passengerName' : ''}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(color: t.line),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: QrImageView(
              data: url,
              size: size,
              padding: EdgeInsets.zero,
              backgroundColor: const Color(0xFFFFFFFF),
              errorCorrectionLevel: QrErrorCorrectLevel.M,
              semanticsLabel: label,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Escanea para verificar',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
