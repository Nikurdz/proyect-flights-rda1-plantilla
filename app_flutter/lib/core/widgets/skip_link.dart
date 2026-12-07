import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// «Saltar al contenido» (`Header.tsx`): el primer elemento al tabular, oculto
/// hasta que recibe el foco; lleva el foco al contenido de la página para no
/// recorrer toda la cabecera en cada ruta.
class SkipLink extends StatefulWidget {
  const SkipLink({required this.target, super.key});

  final FocusNode target;

  @override
  State<SkipLink> createState() => _SkipLinkState();
}

class _SkipLinkState extends State<SkipLink> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return SizedBox(
      height: _focused ? 48 : 0,
      child: ClipRect(
        child: TextButton(
          onPressed: widget.target.requestFocus,
          onFocusChange: (value) => setState(() => _focused = value),
          style: TextButton.styleFrom(
            backgroundColor: t.ink,
            foregroundColor: t.onInk,
            minimumSize: const Size(48, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: const RoundedRectangleBorder(),
            alignment: Alignment.centerLeft,
          ),
          child: const Text('Saltar al contenido'),
        ),
      ),
    );
  }
}
