import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

/// Agrega a la cuenta un viaje comprado antes como invitado, con su código y el
/// apellido de un pasajero (`AddTripForm.tsx`).
class AddTripForm extends ConsumerStatefulWidget {
  const AddTripForm({super.key});

  @override
  ConsumerState<AddTripForm> createState() => _AddTripFormState();
}

class _AddTripFormState extends ConsumerState<AddTripForm> {
  final _code = TextEditingController();
  final _surname = TextEditingController();
  var _open = false;
  var _busy = false;
  var _submitted = false;
  Object? _error;
  String? _added;

  @override
  void dispose() {
    _code.dispose();
    _surname.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _code.text.trim().toUpperCase();
    final surname = _surname.text.trim();
    setState(() => _submitted = true);
    if (value.isEmpty || surname.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _added = null;
    });
    try {
      final isOrder = value.startsWith('ORD-');
      final order = await ref
          .read(ordersRepositoryProvider)
          .vincular(
            numero: isOrder ? value : null,
            pnr: isOrder ? null : value,
            apellido: surname,
          );
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            'Viaje agregado. La orden ${order.numeroOrden} ya está en tu '
            'cuenta.',
          ),
        ),
      );
      setState(() {
        _added = order.numeroOrden;
        _submitted = false;
      });
      _code.clear();
      _surname.clear();
      ref.read(historialProvider.notifier).reload();
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    if (!_open) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(() => _open = true),
          icon: Icon(LucideIcons.plus, size: 14, color: t.goldText),
          label: Text(
            '¿Compraste sin cuenta? Agrega tu viaje',
            style: text.labelLarge?.copyWith(
              color: t.goldText,
              decoration: TextDecoration.underline,
              decorationColor: t.goldText,
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Agregar un viaje a mi cuenta', style: text.titleLarge),
            const SizedBox(height: 2),
            Text(
              'Si compraste antes de crear tu cuenta, escribe el código de '
              'reserva (o el número de orden) y el apellido de un pasajero.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              ProblemAlert(
                error: _error!,
                title: 'No pudimos agregar el viaje',
              ),
              const SizedBox(height: 12),
            ],
            if (_added != null) ...[
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(LucideIcons.circleCheck, size: 16, color: t.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Listo: agregamos la orden $_added a tu cuenta.',
                        style: text.bodyMedium?.copyWith(
                          color: t.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            FormRow(
              gap: 12,
              children: [
                RamTextField(
                  label: 'Código de reserva u orden',
                  fieldKey: const ValueKey('trip-code'),
                  controller: _code,
                  hint: 'ABC123 o ORD-…',
                  textCapitalization: TextCapitalization.characters,
                  errorText: _submitted && _code.text.trim().isEmpty
                      ? 'Escribe el código de reserva o el número de orden.'
                      : null,
                  onChanged: (_) => setState(() {}),
                ),
                RamTextField(
                  label: 'Apellido de un pasajero',
                  fieldKey: const ValueKey('trip-surname'),
                  controller: _surname,
                  hint: 'Pérez',
                  textCapitalization: TextCapitalization.words,
                  errorText: _submitted && _surname.text.trim().isEmpty
                      ? 'Escribe el apellido de un pasajero.'
                      : null,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: RamButton(
                label: 'Agregar a mi cuenta',
                loading: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
