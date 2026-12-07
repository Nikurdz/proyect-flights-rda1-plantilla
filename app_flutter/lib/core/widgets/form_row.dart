import 'package:material_ui/material_ui.dart';

/// Campos en una fila cuando hay sitio y apilados cuando no (el equivalente de
/// `grid-cols-1 sm:grid-cols-N`).
class FormRow extends StatelessWidget {
  const FormRow({
    required this.children,
    this.flexes,
    this.breakpoint = 640,
    this.gap = 16,
    super.key,
  });

  final List<Widget> children;

  /// Peso de cada columna (por defecto, iguales).
  final List<int>? flexes;

  /// Ancho de pantalla a partir del cual se ponen en fila.
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    // Se decide con el ancho de la pantalla, no con un `LayoutBuilder`: los
    // campos de texto reconstruidos dentro de la fase de layout fallan al
    // salir de la ruta.
    final wide = MediaQuery.sizeOf(context).width >= breakpoint;
    if (!wide || children.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(flex: flexes?[i] ?? 1, child: children[i]),
        ],
      ],
    );
  }
}
