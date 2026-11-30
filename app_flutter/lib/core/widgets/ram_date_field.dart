import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';

/// Campo de fecha: se escribe como DD/MM/AAAA (las barras se ponen solas) o se
/// elige en el calendario. El valor es un día AAAA-MM-DD, o vacío si está
/// incompleto o no existe.
class RamDateField extends StatefulWidget {
  const RamDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.helper,
    this.errorText,
    this.enabled = true,
    this.fieldKey,
    super.key,
  });

  final String label;

  /// AAAA-MM-DD o vacío.
  final String value;
  final ValueChanged<String> onChanged;

  /// Primer y último día que ofrece el calendario (AAAA-MM-DD).
  final String? min;
  final String? max;
  final String? helper;
  final String? errorText;
  final bool enabled;
  final Key? fieldKey;

  @override
  State<RamDateField> createState() => _RamDateFieldState();
}

class _RamDateFieldState extends State<RamDateField> {
  late final TextEditingController _controller = TextEditingController(
    text: ymdToDisplay(widget.value),
  );

  @override
  void didUpdateWidget(RamDateField old) {
    super.didUpdateWidget(old);
    // Si el valor cambia desde fuera (calendario, restablecer), se refleja;
    // si coincide con lo escrito se deja el texto como está.
    if (displayToYmd(_controller.text) != widget.value &&
        widget.value != old.value) {
      _controller.text = ymdToDisplay(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final min = widget.min != null ? parseYmd(widget.min!) : DateTime.utc(1900);
    final max = widget.max != null ? parseYmd(widget.max!) : DateTime.utc(2100);
    final current = widget.value.isNotEmpty ? parseYmd(widget.value) : max;
    var initial = current;
    if (initial.isBefore(min)) initial = min;
    if (initial.isAfter(max)) initial = max;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(min.year, min.month, min.day),
      lastDate: DateTime(max.year, max.month, max.day),
      helpText: widget.label,
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (picked == null) return;
    widget.onChanged(
      formatYmd(DateTime.utc(picked.year, picked.month, picked.day)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: text.labelLarge),
        const SizedBox(height: 6),
        TextField(
          key: widget.fieldKey,
          controller: _controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9/]')),
            TextInputFormatter.withFunction((old, value) {
              final formatted = formatDateInput(value.text);
              return TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }),
          ],
          style: text.bodyMedium,
          onChanged: (v) => widget.onChanged(displayToYmd(v)),
          decoration: InputDecoration(
            hintText: 'DD/MM/AAAA',
            errorText: widget.errorText,
            errorMaxLines: 3,
            suffixIcon: IconButton(
              tooltip: 'Elegir ${widget.label.toLowerCase()} en el calendario',
              icon: Icon(LucideIcons.calendar, size: 18, color: t.muted),
              onPressed: widget.enabled ? _pick : null,
            ),
          ),
        ),
        if (widget.helper != null && widget.errorText == null) ...[
          const SizedBox(height: 6),
          Text(widget.helper!, style: text.bodySmall?.copyWith(color: t.muted)),
        ],
      ],
    );
  }
}
