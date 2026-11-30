import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

/// La página que abre el QR de un pasajero: dice si el billete es auténtico y
/// está emitido, sin ningún dato personal (`VerifyTicketPage.tsx`).
class VerifyTicketPage extends ConsumerWidget {
  const VerifyTicketPage({required this.codigo, super.key});

  /// El código firmado del billete, tal como viene en la URL.
  final String codigo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(verificacionProvider(codigo));

    Widget body() {
      return async.when(
        loading: () => const LoadingBlock(
          label: 'Verificando el billete',
          child: Skeleton(height: 160, radius: 16),
        ),
        error: (e, _) => ProblemAlert(
          error: e,
          title: 'No pudimos verificar el billete',
          onRetry: () => ref.invalidate(verificacionProvider(codigo)),
        ),
        data: (data) {
          if (data.valido) {
            return Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Icon(LucideIcons.circleCheck, size: 56, color: t.success),
                  const SizedBox(height: 16),
                  Text(
                    'Billete válido',
                    style: text.titleLarge?.copyWith(color: t.success),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      children: [
                        TextSpan(text: 'Estado: ', style: text.bodySmall),
                        TextSpan(
                          text: ticketStateLabel(data.estado),
                          style: text.bodySmall?.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (data.pnr != null) ...[
                          TextSpan(
                            text: ' · Código de reserva ',
                            style: text.bodySmall,
                          ),
                          TextSpan(
                            text: data.pnr,
                            style: numStyle(
                              text.bodySmall!.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final it in data.itinerarios)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.paper,
                          borderRadius: BorderRadius.circular(RamRadius.xl),
                          border: Border.all(color: t.line),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vuelo ${it.numeroVuelo}: ${it.origen} a ${it.destino}',
                                  style: text.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Sale el ${formatDateTime(it.salida)} (hora local)',
                                  style: numStyle(text.bodySmall!),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Por privacidad no mostramos nombres ni datos de contacto.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ],
              ),
            );
          }
          return Semantics(
            liveRegion: true,
            child: Column(
              children: [
                Icon(LucideIcons.shieldAlert, size: 56, color: t.danger),
                const SizedBox(height: 12),
                Text(
                  'No pudimos validar este billete',
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(color: t.danger),
                ),
                const SizedBox(height: 8),
                Text(
                  'El código no es auténtico, fue alterado o el billete ya no '
                  'está emitido. Si crees que es un error, recupera tu viaje '
                  'con tu código de reserva y apellido.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
                const SizedBox(height: 16),
                RamButton(
                  label: 'Gestionar mi viaje',
                  variant: RamButtonVariant.secondary,
                  onPressed: () => context.go('/recuperar-orden'),
                ),
              ],
            ),
          );
        },
      );
    }

    return ColoredBox(
      color: t.paper,
      child: ContentWidth(
        maxWidth: 512,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Verificación de billete',
                      style: text.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 24),
                  body(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
