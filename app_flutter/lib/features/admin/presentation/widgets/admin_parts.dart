import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';

/// El color del texto de un [Tone] de observabilidad.
Color toneColor(RamTokens t, Tone tone) => switch (tone) {
  Tone.success => t.success,
  Tone.warning => t.warning,
  Tone.danger => t.danger,
  Tone.secondary => t.ink,
};

BadgeTone badgeTone(Tone tone) => switch (tone) {
  Tone.success => BadgeTone.success,
  Tone.warning => BadgeTone.warning,
  Tone.danger => BadgeTone.danger,
  Tone.secondary => BadgeTone.neutral,
};

BadgeTone auditBadgeTone(AuditTone tone) => switch (tone) {
  AuditTone.success => BadgeTone.success,
  AuditTone.warning => BadgeTone.warning,
  AuditTone.danger => BadgeTone.danger,
  AuditTone.neutral => BadgeTone.neutral,
};

/// Aviso con fondo dorado suave (`role="note"` de React): explica algo que la
/// persona debe saber antes de actuar.
class AdminNote extends StatelessWidget {
  const AdminNote({
    required this.child,
    this.icon = LucideIcons.info,
    this.tone = BadgeTone.neutral,
    this.live = false,
    super.key,
  });

  /// Aviso de texto simple.
  factory AdminNote.text(
    String text, {
    IconData icon = LucideIcons.info,
    BadgeTone tone = BadgeTone.neutral,
    bool live = false,
    Key? key,
  }) => AdminNote(
    key: key,
    icon: icon,
    tone: tone,
    live: live,
    child: Text(text),
  );

  final Widget child;
  final IconData icon;
  final BadgeTone tone;

  /// Se anuncia a los lectores de pantalla cuando aparece.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final warn = tone == BadgeTone.warning;
    final fg = warn ? t.warning : t.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: live,
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: warn ? t.warningSoft : t.goldSoft,
            borderRadius: BorderRadius.circular(RamRadius.xl),
            border: Border.all(color: warn ? t.warning : t.line),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 16, color: fg),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: (text.bodySmall ?? const TextStyle()).copyWith(
                      color: fg,
                    ),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un bloque con título, ayuda y contenido (`Panel` de observabilidad).
class AdminPanel extends StatelessWidget {
  const AdminPanel({
    required this.title,
    required this.child,
    this.hint,
    this.trailing,
    super.key,
  });

  final String title;
  final String? hint;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: DecoratedBox(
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
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: text.titleSmall),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              if (hint != null) ...[
                const SizedBox(height: 2),
                Text(hint!, style: text.bodySmall),
              ],
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Paginación numerada «N elemento(s) · página X de Y» con Anterior y
/// Siguiente.
class PaginationBar extends StatelessWidget {
  const PaginationBar({
    required this.label,
    required this.summary,
    required this.canPrevious,
    required this.canNext,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  /// Nombre de la barra para lectores de pantalla.
  final String label;
  final String summary;
  final bool canPrevious;
  final bool canNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Semantics(
      container: true,
      label: label,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(summary, style: Theme.of(context).textTheme.bodySmall),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RamButton(
                label: 'Anterior',
                variant: RamButtonVariant.secondary,
                onPressed: canPrevious ? onPrevious : null,
              ),
              const SizedBox(width: 8),
              RamButton(
                label: 'Siguiente',
                variant: RamButtonVariant.secondary,
                onPressed: canNext ? onNext : null,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// «Exportar CSV» de las páginas de finanzas y trazabilidad: pide el texto,
/// lo entrega a [FileSaver] (descarga en web, compartir en Android, Descargas
/// en Windows) y avisa; si falla, explica por qué.
class CsvExportBar extends ConsumerStatefulWidget {
  const CsvExportBar({
    required this.note,
    required this.filenamePrefix,
    required this.fetch,
    this.errorContext,
    super.key,
  });

  /// Qué incluye el archivo.
  final String note;

  /// Prefijo del nombre: `facturacion-booking` -> `facturacion-booking-AAAA-MM-DD.csv`.
  final String filenamePrefix;
  final Future<String> Function() fetch;
  final AdminContext? errorContext;

  @override
  ConsumerState<CsvExportBar> createState() => _CsvExportBarState();
}

class _CsvExportBarState extends ConsumerState<CsvExportBar> {
  var _exporting = false;
  Object? _error;

  Future<void> _export() async {
    setState(() {
      _exporting = true;
      _error = null;
    });
    try {
      final csv = await widget.fetch();
      final now = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final saved = await ref
          .read(fileSaverProvider)
          .saveText(
            filename: '${widget.filenamePrefix}-$now.csv',
            content: csv,
          );
      if (!mounted) return;
      showAdminToast(
        context,
        saved.shared
            ? 'Listo para compartir ${saved.name}.'
            : saved.location != null
            ? 'Guardado en ${saved.location}.'
            : 'Descargado ${saved.name}.',
      );
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  widget.note,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              RamButton(
                label: 'Exportar CSV',
                icon: LucideIcons.download,
                variant: RamButtonVariant.secondary,
                loading: _exporting,
                onPressed: _export,
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ProblemAlert(
              error: _error!,
              message: widget.errorContext == null
                  ? null
                  : adminErrorMessage(_error, widget.errorContext!),
            ),
          ),
      ],
    );
  }
}

/// Un indicador con etiqueta, valor grande y nota (KPI de observabilidad,
/// totales de la conciliación).
class KpiTile extends StatelessWidget {
  const KpiTile({
    required this.label,
    required this.value,
    this.color,
    this.note,
    this.background,
    this.labelColor,
    super.key,
  });

  final String label;
  final Widget value;
  final Color? color;
  final String? note;
  final Color? background;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final fg = color ?? t.ink;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background ?? t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: text.bodySmall?.copyWith(color: labelColor ?? t.muted),
              ),
              const SizedBox(height: 4),
              DefaultTextStyle.merge(
                style: ramStyle(
                  22,
                  28,
                  fg,
                  weight: 700,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                child: value,
              ),
              if (note != null) ...[
                const SizedBox(height: 2),
                Text(
                  note!,
                  style: text.bodySmall?.copyWith(color: labelColor ?? t.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Insignia de estado de la trazabilidad: color, icono y texto (nunca solo
/// color).
class TraceStatusBadge extends StatelessWidget {
  const TraceStatusBadge({required this.estado, super.key});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final e = estadoTraza(estado);
    final (Color bg, Color fg, IconData icon) = switch (e.tone) {
      AuditTone.success => (t.successSoft, t.success, LucideIcons.circleCheck),
      AuditTone.danger => (t.dangerSoft, t.danger, LucideIcons.circleX),
      AuditTone.warning => (
        t.warningSoft,
        t.warning,
        LucideIcons.triangleAlert,
      ),
      AuditTone.neutral => (t.line, t.ink, LucideIcons.circleDashed),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
            Text(e.label, style: ramStyle(11, 16, fg, weight: 700)),
          ],
        ),
      ),
    );
  }
}

/// Casilla con su texto (y una línea de ayuda) en un solo objetivo táctil de
/// 44 px; no usa `ListTile`, que no admite un fondo pintado detrás.
class LabeledCheckbox extends StatelessWidget {
  const LabeledCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    this.helper,
    super.key,
  });

  final String label;
  final String? helper;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Checkbox(
                  value: value,
                  onChanged: onChanged == null
                      ? null
                      : (v) => onChanged!(v ?? false),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, right: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.labelLarge),
                      if (helper != null) Text(helper!, style: text.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
