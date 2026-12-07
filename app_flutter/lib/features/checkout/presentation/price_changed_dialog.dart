import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';

/// La tarifa cambió mientras se compraba: hay que aceptar el nuevo total o
/// buscar otro vuelo. No se cierra tocando fuera.
///
/// Devuelve la oferta actualizada si se aceptó el nuevo precio, o `null` si se
/// eligió buscar otro vuelo.
Future<OfertaView?> showPriceChanged(
  BuildContext context, {
  required String ofertaId,
  required Monto anterior,
  required Monto nuevo,
}) => showDialog<OfertaView?>(
  context: context,
  barrierDismissible: false,
  builder: (context) =>
      PriceChangedDialog(ofertaId: ofertaId, anterior: anterior, nuevo: nuevo),
);

class PriceChangedDialog extends ConsumerStatefulWidget {
  const PriceChangedDialog({
    required this.ofertaId,
    required this.anterior,
    required this.nuevo,
    super.key,
  });

  final String ofertaId;
  final Monto anterior;
  final Monto nuevo;

  @override
  ConsumerState<PriceChangedDialog> createState() => _PriceChangedDialogState();
}

class _PriceChangedDialogState extends ConsumerState<PriceChangedDialog> {
  var _submitting = false;
  Object? _error;

  Future<void> _accept() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final updated = await ref
          .read(offersRepositoryProvider)
          .aceptarPrecio(widget.ofertaId, widget.nuevo.monto);
      if (mounted) Navigator.of(context).pop(updated);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        side: BorderSide(color: t.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('El precio cambió', style: text.headlineSmall),
              ),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.warningSoft,
                  borderRadius: BorderRadius.circular(RamRadius.lg),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        LucideIcons.triangleAlert,
                        size: 20,
                        color: t.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'La aerolínea actualizó la tarifa mientras comprabas. '
                          'Tus asientos siguen apartados si aceptas el nuevo total.',
                          style: text.bodySmall?.copyWith(color: t.warning),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                ProblemAlert(error: _error!),
              ],
              const SizedBox(height: 16),
              _PriceBox(
                label: 'Precio anterior',
                amount: widget.anterior,
                size: MoneySize.lg,
                muted: true,
              ),
              const SizedBox(height: 12),
              _PriceBox(
                label: 'Precio nuevo',
                amount: widget.nuevo,
                size: MoneySize.xl,
                emphasized: true,
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 12,
                children: [
                  RamButton(
                    label: 'Buscar otro vuelo',
                    variant: RamButtonVariant.secondary,
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                  RamButton(
                    label: _submitting
                        ? 'Confirmando…'
                        : 'Pagar el nuevo precio',
                    loading: _submitting,
                    onPressed: _accept,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({
    required this.label,
    required this.amount,
    required this.size,
    this.muted = false,
    this.emphasized = false,
  });

  final String label;
  final Monto amount;
  final MoneySize size;
  final bool muted;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: ${amount.formatted}',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(
              color: emphasized ? t.ink : t.line,
              width: emphasized ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: emphasized ? text.labelLarge : text.bodySmall,
                ),
                const SizedBox(height: 4),
                MoneyText(
                  amount: amount.monto,
                  currency: amount.moneda,
                  size: size,
                  color: muted ? t.muted : t.ink,
                  strike: muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
