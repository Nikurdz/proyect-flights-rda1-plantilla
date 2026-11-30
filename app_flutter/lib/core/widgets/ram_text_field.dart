import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Campo de texto del kit RAM: etiqueta siempre visible encima (no un
/// placeholder que desaparece), ayuda y error debajo.
class RamTextField extends StatelessWidget {
  const RamTextField({
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onSubmitted,
    this.onChanged,
    this.onEditingComplete,
    this.prefixIcon,
    this.suffix,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.fieldKey,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final Widget? prefixIcon;
  final Widget? suffix;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final Key? fieldKey;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.labelLarge),
        const SizedBox(height: 6),
        TextFormField(
          key: fieldKey,
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onFieldSubmitted: onSubmitted,
          onChanged: onChanged,
          onEditingComplete: onEditingComplete,
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          enabled: enabled,
          autofocus: autofocus,
          focusNode: focusNode,
          style: text.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            errorMaxLines: 3,
            counterText: '',
            prefixIcon: prefixIcon,
            suffixIcon: suffix,
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 6),
          Text(helper!, style: text.bodySmall?.copyWith(color: t.muted)),
        ],
      ],
    );
  }
}
