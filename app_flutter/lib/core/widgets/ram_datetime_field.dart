import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';

final _timeRe = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// Pone los dos puntos mientras se escribe: "0830" -> "08:30".
String formatTimeInput(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  final cut = digits.length > 4 ? digits.substring(0, 4) : digits;
  return cut.length <= 2 ? cut : '${cut.substring(0, 2)}:${cut.substring(2)}';
}

/// Fecha y hora escritas en hora de Ecuador (el `datetime-local` de React).
/// El valor es `AAAA-MM-DDTHH:mm`, o vacío mientras falte una parte o no sea
/// válida. La fecha se escribe como DD/MM/AAAA o se elige en el calendario; la
/// hora, como HH:MM en 24 horas.
class RamDateTimeField extends StatefulWidget {
  const RamDateTimeField({
    required this.label,
    required this.onChanged,
    this.initialValue = '',
    this.min,
    this.max,
    this.helper,
    this.errorText,
    this.keyName,
    super.key,
  });

  final String label;

  /// `AAAA-MM-DDTHH:mm` con el que arranca el campo.
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? min;
  final String? max;
  final String? helper;
  final String? errorText;

  /// Nombre base de las claves de los dos campos (`<nombre>` y `<nombre>-hora`),
  /// para localizarlos en las pruebas.
  final String? keyName;

  @override
  State<RamDateTimeField> createState() => _RamDateTimeFieldState();
}

class _RamDateTimeFieldState extends State<RamDateTimeField> {
  late String _date = widget.initialValue.length >= 10
      ? widget.initialValue.substring(0, 10)
      : '';
  late final TextEditingController _time = TextEditingController(
    text: widget.initialValue.length >= 16
        ? widget.initialValue.substring(11, 16)
        : '',
  );

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _emit() {
    final time = _time.text;
    widget.onChanged(
      _date.isNotEmpty && _timeRe.hasMatch(time) ? '${_date}T$time' : '',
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: RamDateField(
                fieldKey: widget.keyName == null
                    ? null
                    : ValueKey<String>(widget.keyName!),
                label: '${widget.label} · fecha',
                value: _date,
                min: widget.min,
                max: widget.max,
                errorText: widget.errorText == null ? null : '',
                onChanged: (v) {
                  setState(() => _date = v);
                  _emit();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: RamTextField(
                fieldKey: widget.keyName == null
                    ? null
                    : ValueKey<String>('${widget.keyName}-hora'),
                label: 'Hora',
                controller: _time,
                hint: 'HH:MM',
                keyboardType: TextInputType.number,
                errorText: widget.errorText == null ? null : '',
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9:]')),
                  TextInputFormatter.withFunction((old, value) {
                    final formatted = formatTimeInput(value.text);
                    return TextEditingValue(
                      text: formatted,
                      selection: TextSelection.collapsed(
                        offset: formatted.length,
                      ),
                    );
                  }),
                ],
                onChanged: (_) => _emit(),
              ),
            ),
          ],
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: text.bodySmall?.copyWith(color: t.danger),
          ),
        ] else if (widget.helper != null) ...[
          const SizedBox(height: 6),
          Text(widget.helper!, style: text.bodySmall?.copyWith(color: t.muted)),
        ],
      ],
    );
  }
}
