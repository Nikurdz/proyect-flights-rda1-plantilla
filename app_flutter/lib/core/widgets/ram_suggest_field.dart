import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';

/// Una sugerencia de [RamSuggestField] (`Suggestion` de React).
class Suggestion {
  const Suggestion(this.value, {this.label, this.hint});

  /// Lo que se escribe en el campo al elegirla.
  final String value;

  /// Texto visible; por defecto, el valor.
  final String? label;

  /// Texto secundario (ciudad, rol…). También se usa al filtrar.
  final String? hint;
}

/// Minúsculas y sin acentos, para comparar lo escrito con las opciones.
String normalizeText(String text) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final b = StringBuffer();
  for (final ch in text.toLowerCase().trim().split('')) {
    final i = from.indexOf(ch);
    b.write(i < 0 ? ch : to[i]);
  }
  return b.toString();
}

/// Filtra en vivo: primero las que empiezan por lo escrito, luego las que lo
/// contienen. Sin texto, las primeras [max].
List<Suggestion> filterSuggestions(
  List<Suggestion> suggestions,
  String query, {
  int max = 8,
}) {
  final q = normalizeText(query);
  if (q.isEmpty) return suggestions.take(max).toList();
  final starts = <Suggestion>[];
  final contains = <Suggestion>[];
  for (final s in suggestions) {
    final value = normalizeText(s.value);
    final haystack =
        '$value ${normalizeText(s.label ?? '')} ${normalizeText(s.hint ?? '')}';
    if (value.startsWith(q)) {
      starts.add(s);
    } else if (haystack.contains(q)) {
      contains.add(s);
    }
  }
  return [...starts, ...contains].take(max).toList();
}

/// Sugerencias sin repetir a partir de valores ya cargados en la pantalla.
List<Suggestion> uniqueSuggestions(
  Iterable<String?> values, {
  int limit = 100,
}) {
  final seen = <String>{};
  return [
    for (final v in values)
      if (v != null && v.isNotEmpty && seen.add(v)) Suggestion(v),
  ].take(limit).toList();
}

/// Campo de texto con sugerencias en vivo (`SuggestInput`): se puede escribir
/// cualquier valor; las sugerencias solo ayudan.
class RamSuggestField extends StatefulWidget {
  const RamSuggestField({
    required this.label,
    required this.controller,
    required this.suggestions,
    this.hint,
    this.helper,
    this.errorText,
    this.maxLength,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
    this.fieldKey,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final List<Suggestion> suggestions;
  final String? hint;
  final String? helper;
  final String? errorText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final Key? fieldKey;

  @override
  State<RamSuggestField> createState() => _RamSuggestFieldState();
}

class _RamSuggestFieldState extends State<RamSuggestField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => RawAutocomplete<Suggestion>(
        textEditingController: widget.controller,
        focusNode: _focus,
        displayStringForOption: (s) => s.value,
        optionsBuilder: (value) =>
            filterSuggestions(widget.suggestions, value.text),
        onSelected: (s) => widget.onChanged?.call(s.value),
        fieldViewBuilder: (context, controller, focusNode, onSubmit) =>
            RamTextField(
              fieldKey: widget.fieldKey,
              label: widget.label,
              controller: controller,
              focusNode: focusNode,
              hint: widget.hint,
              helper: widget.helper,
              errorText: widget.errorText,
              maxLength: widget.maxLength,
              textCapitalization: widget.textCapitalization,
              onChanged: widget.onChanged,
            ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Material(
              color: t.surface,
              elevation: 4,
              borderRadius: BorderRadius.circular(RamRadius.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: c.maxWidth,
                  maxHeight: 240,
                ),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final s in options)
                      InkWell(
                        onTap: () => onSelected(s),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Text(s.label ?? s.value, style: text.bodyMedium),
                              if (s.hint != null) ...[
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    s.hint!,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
