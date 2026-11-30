import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';

/// Abre un formulario o un detalle del back office: en pantallas estrechas (<
/// 600, p. ej. Android) ocupa toda la pantalla con su barra de título; en las
/// demás es un diálogo centrado. El [builder] devuelve un [AdminDialogFrame].
Future<T?> showAdminDialog<T>(BuildContext context, WidgetBuilder builder) {
  // Escape cierra el diálogo (con `barrierDismissible: false` Flutter no lo
  // hace solo): igual que `Dialog.tsx` en React. `maybePop` respeta un
  // `PopScope` que pida confirmar.
  Widget withEscape(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          Navigator.of(context).maybePop(),
    },
    // El atajo solo se oye si el foco está dentro: sin campo con foco, lo toma
    // el propio diálogo.
    child: Focus(autofocus: true, skipTraversal: true, child: builder(context)),
  );
  if (context.screenSize == ScreenSize.compact) {
    return Navigator.of(context, rootNavigator: true).push<T>(
      MaterialPageRoute<T>(fullscreenDialog: true, builder: withEscape),
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: false,
    builder: withEscape,
  );
}

/// El contenido de un diálogo del back office, con la forma que le toca por el
/// ancho: pantalla completa con las acciones fijas abajo, o diálogo con título,
/// cuerpo con scroll y acciones.
class AdminDialogFrame extends StatelessWidget {
  const AdminDialogFrame({
    required this.title,
    required this.child,
    this.description,
    this.actions = const [],
    this.maxWidth = 640,
    this.onClose,
    super.key,
  });

  final String title;
  final String? description;
  final Widget child;

  /// Botones de abajo, de izquierda a derecha (la acción principal al final).
  final List<Widget> actions;
  final double maxWidth;

  /// Qué hacer al cerrar con la X; por defecto cierra la ruta.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final close = onClose ?? () => Navigator.of(context).maybePop();
    final compact = context.screenSize == ScreenSize.compact;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description != null) ...[
          Text(description!, style: text.bodySmall),
          const SizedBox(height: 16),
        ],
        child,
      ],
    );

    if (compact) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: t.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Cerrar',
            icon: const Icon(LucideIcons.x),
            onPressed: close,
          ),
          title: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium,
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: t.line),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: body,
          ),
        ),
        bottomNavigationBar: actions.isEmpty
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: actions,
                    ),
                  ),
                ),
              ),
      );
    }

    return Dialog(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        side: BorderSide(color: t.line),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: text.titleLarge),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(LucideIcons.x),
                    onPressed: close,
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: body,
              ),
            ),
            if (actions.isNotEmpty)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pide confirmar una acción y la ejecuta. En pantallas estrechas se abre como
/// hoja inferior; en las demás, como diálogo. Mientras [onConfirm] corre el
/// botón queda en carga; si falla, el error se muestra aquí mismo (con el texto
/// de [errorContext]) y la persona puede reintentar o volver.
///
/// Devuelve `true` si la acción se hizo.
Future<bool> showAdminConfirm(
  BuildContext context, {
  required String title,
  required Widget body,
  required String confirmLabel,
  required Future<void> Function() onConfirm,
  String cancelLabel = 'Volver',
  bool destructive = false,
  AdminContext? errorContext,
}) async {
  Widget content(BuildContext ctx) => _ConfirmBody(
    title: title,
    body: body,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    destructive: destructive,
    onConfirm: onConfirm,
    errorContext: errorContext,
  );
  final result = context.screenSize == ScreenSize.compact
      ? await showModalBottomSheet<bool>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          isDismissible: false,
          enableDrag: false,
          showDragHandle: true,
          builder: content,
        )
      : await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Dialog(
            backgroundColor: ctx.ram.surface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RamRadius.xl),
              side: BorderSide(color: ctx.ram.line),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: content(ctx),
            ),
          ),
        );
  return result ?? false;
}

class _ConfirmBody extends StatefulWidget {
  const _ConfirmBody({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    required this.onConfirm,
    required this.errorContext,
  });

  final String title;
  final Widget body;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final Future<void> Function() onConfirm;
  final AdminContext? errorContext;

  @override
  State<_ConfirmBody> createState() => _ConfirmBodyState();
}

class _ConfirmBodyState extends State<_ConfirmBody> {
  var _loading = false;
  Object? _error;

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onConfirm();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = context.screenSize == ScreenSize.compact;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final actions = [
      RamButton(
        label: widget.cancelLabel,
        variant: RamButtonVariant.secondary,
        expand: compact,
        onPressed: _loading ? null : () => Navigator.of(context).pop(false),
      ),
      RamButton(
        label: widget.confirmLabel,
        variant: widget.destructive
            ? RamButtonVariant.danger
            : RamButtonVariant.primary,
        expand: compact,
        loading: _loading,
        onPressed: _run,
      ),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 20 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(widget.title, style: text.titleLarge),
          ),
          const SizedBox(height: 12),
          DefaultTextStyle.merge(
            style: text.bodyMedium ?? const TextStyle(),
            child: widget.body,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ProblemAlert(
              error: _error!,
              message: widget.errorContext == null
                  ? null
                  : adminErrorMessage(_error, widget.errorContext!),
            ),
          ],
          const SizedBox(height: 20),
          if (compact)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [actions[1], const SizedBox(height: 8), actions[0]],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [actions[0], const SizedBox(width: 8), actions[1]],
            ),
        ],
      ),
    );
  }
}

/// Avisa en una franja inferior que una acción salió bien.
void showAdminToast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
