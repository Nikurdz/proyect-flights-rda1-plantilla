import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/localidad.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/features/search/application/catalog_providers.dart';

/// Una fila que no es un aeropuerto: «sin resultados» o «no se pudo cargar».
class _Notice {
  const _Notice(this.message, {this.isError = false});

  final String message;
  final bool isError;
}

/// Selector de aeropuerto con autocompletado (combobox): con el campo vacío
/// lista todo el catálogo; al escribir, filtra con `GET localidades?q=`. Las
/// flechas mueven, Enter elige y Escape cierra.
class AirportPicker extends ConsumerStatefulWidget {
  const AirportPicker({
    required this.label,
    required this.placeholder,
    required this.value,
    required this.onChanged,
    required this.icon,
    this.error,
    super.key,
  });

  final String label;
  final String placeholder;

  /// Código IATA elegido, o vacío.
  final String value;
  final ValueChanged<String> onChanged;
  final IconData icon;
  final String? error;

  @override
  ConsumerState<AirportPicker> createState() => _AirportPickerState();
}

class _AirportPickerState extends ConsumerState<AirportPicker> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  /// "Quito (UIO)": la ciudad primero, el código entre paréntesis.
  String _display(String iata) {
    if (iata.isEmpty) return '';
    final city = ref.read(localidadesPorCodigoProvider)[iata]?.ciudad;
    return city == null ? iata : '$city ($iata)';
  }

  void _onFocus() {
    // Se aplaza al cuadro siguiente: el foco también cambia al desmontar el
    // campo, cuando el árbol no admite todavía cambios de texto.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_focus.hasFocus) {
        // Al entrar se ve el catálogo completo, no el texto de la selección.
        _controller.clear();
      } else {
        _controller.text = _display(widget.value);
      }
    });
  }

  Future<Iterable<Object>> _options(TextEditingValue value) async {
    // El texto de la selección («Quito (UIO)») no es una búsqueda.
    final query = value.text == _display(widget.value) ? '' : value.text.trim();
    try {
      final list = await ref.read(localidadesProvider(query).future);
      if (list.isEmpty) {
        return [_Notice('No encontramos aeropuertos para «$query».')];
      }
      return list;
    } on Object {
      ref.invalidate(localidadesProvider(query));
      return [
        const _Notice(
          'No pudimos cargar los aeropuertos. Toca aquí para reintentar.',
          isError: true,
        ),
      ];
    }
  }

  /// Ancho del campo, para que la lista de opciones lo iguale.
  double get _fieldWidth {
    final box = _fieldKey.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.width : 320;
  }

  void _retry() {
    final text = _controller.text;
    _controller
      ..text = ''
      ..text = text;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    // Mantiene el texto al día con el valor (inversión, atajos, catálogo
    // cargado después) mientras la persona no está escribiendo.
    ref.listen(localidadesPorCodigoProvider, (_, _) {
      if (!_focus.hasFocus) _controller.text = _display(widget.value);
    });
    if (!_focus.hasFocus) {
      final shown = _display(widget.value);
      if (_controller.text != shown) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_focus.hasFocus) {
            _controller.text = _display(widget.value);
          }
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: text.labelLarge),
        const SizedBox(height: 6),
        RawAutocomplete<Object>(
          textEditingController: _controller,
          focusNode: _focus,
          optionsBuilder: _options,
          displayStringForOption: (o) =>
              o is Localidad ? '${o.ciudad} (${o.iata})' : _controller.text,
          onSelected: (o) {
            if (o is Localidad) {
              widget.onChanged(o.iata);
              _focus.unfocus();
            } else if (o is _Notice && o.isError) {
              _retry();
            }
          },
          fieldViewBuilder: (context, controller, focusNode, submit) {
            return Semantics(
              label: widget.label,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                style: text.bodyMedium,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => submit(),
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  errorText: widget.error,
                  errorMaxLines: 2,
                  prefixIcon: Icon(widget.icon, size: 20, color: t.muted),
                  suffixIcon: widget.value.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Borrar ${widget.label.toLowerCase()}',
                          icon: Icon(LucideIcons.x, size: 16, color: t.muted),
                          onPressed: () {
                            widget.onChanged('');
                            controller.clear();
                            focusNode.requestFocus();
                          },
                        ),
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Material(
                  elevation: 6,
                  color: t.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RamRadius.xl),
                    side: BorderSide(color: t.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: _fieldWidth,
                      minWidth: _fieldWidth,
                      maxHeight: 264,
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (_, _) => Divider(color: t.line),
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        final highlighted =
                            AutocompleteHighlightedOption.of(context) == index;
                        return _OptionRow(
                          option: option,
                          selected:
                              option is Localidad &&
                              option.iata == widget.value,
                          highlighted: highlighted,
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.selected,
    required this.highlighted,
    required this.onTap,
  });

  final Object option;
  final bool selected;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final item = option;
    if (item is _Notice) {
      return InkWell(
        onTap: item.isError ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            item.message,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: item.isError ? t.goldText : t.muted,
              fontWeight: item.isError ? FontWeight.w600 : null,
            ),
          ),
        ),
      );
    }
    final loc = item as Localidad;
    return Semantics(
      selected: selected,
      button: true,
      label: '${loc.ciudad}, ${loc.paisNombre}, ${loc.nombre}, ${loc.iata}',
      child: InkWell(
        onTap: onTap,
        child: ColoredBox(
          color: highlighted ? t.goldSoft : Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Icon(LucideIcons.mapPin, size: 16, color: t.goldText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${loc.ciudad}, ${loc.paisNombre}',
                          style: text.bodyMedium?.copyWith(
                            fontWeight: selected ? FontWeight.w700 : null,
                          ),
                        ),
                        Text(loc.nombre, style: text.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: t.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        loc.iata,
                        style: numStyle(ramStyle(14, 20, t.muted, weight: 500)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
