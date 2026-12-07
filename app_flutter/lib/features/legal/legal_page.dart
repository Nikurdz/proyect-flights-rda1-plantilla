import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/features/legal/legal_blocks.dart';
import 'package:ram_alliance_app/features/legal/legal_pdf.dart';
import 'package:ram_alliance_app/features/orders/presentation/print_service.dart';

const _relatedNav = <(String, String)>[
  ('/transparencia', 'Transparencia'),
  ('/condiciones-transporte', 'Condiciones de transporte'),
  ('/terminos', 'Términos de uso'),
  ('/privacidad', 'Privacidad'),
  ('/ayuda', 'Ayuda'),
];

/// Página legal o de ayuda (`LegalLayout.tsx`): atajos entre documentos, una
/// tarjeta con el título, la versión, «Imprimir» y el contenido. Con
/// `/ruta#ancla` se desplaza a esa sección.
class LegalPage extends ConsumerStatefulWidget {
  const LegalPage({required this.document, this.anchor, super.key});

  final LegalDocument document;

  /// El fragmento de la URL (`#familias`), si hay.
  final String? anchor;

  @override
  ConsumerState<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends ConsumerState<LegalPage> {
  final _keys = <String, GlobalKey>{};
  var _printing = false;

  GlobalKey _keyFor(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _scheduleScroll();
  }

  @override
  void didUpdateWidget(LegalPage old) {
    super.didUpdateWidget(old);
    if (old.anchor != widget.anchor ||
        old.document.path != widget.document.path) {
      _scheduleScroll();
    }
  }

  void _scheduleScroll() => _tryScroll(10);

  /// Al abrir la URL con ancla el shell aún se está montando: reintenta unos
  /// cuadros hasta que la sección y su `Scrollable` existan.
  void _tryScroll(int attemptsLeft) {
    final anchor = widget.anchor;
    if (anchor == null || anchor.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _keys[anchor]?.currentContext;
      if (target != null && Scrollable.maybeOf(target) != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
          alignment: 0.02,
        );
      } else if (attemptsLeft > 0) {
        _tryScroll(attemptsLeft - 1);
      }
    });
  }

  Future<void> _print() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final printer = ref.read(pdfPrinterProvider);
    setState(() => _printing = true);
    try {
      final bytes = await buildLegalPdf(widget.document);
      await printer(bytes, legalPdfName(widget.document));
    } on Object {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('No pudimos preparar el documento. Intenta de nuevo.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final doc = widget.document;
    final compact = context.screenSize == ScreenSize.compact;

    return ContentWidth(
      maxWidth: 896 + 64,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 24 : 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              label: 'Información legal',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (path, label) in _relatedNav)
                    _NavPill(
                      label: label,
                      active: path == doc.path,
                      onTap: () => context.go(path),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(RamRadius.xl),
                border: Border.all(color: t.line),
              ),
              child: Padding(
                padding: EdgeInsets.all(compact ? 24 : 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        doc.title,
                        style: compact
                            ? text.headlineMedium
                            : text.headlineMedium?.copyWith(fontSize: 31),
                      ),
                    ),
                    if (doc.intro != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        doc.intro!,
                        style: text.bodySmall?.copyWith(height: 1.6),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Versión $legalVersion', style: text.labelMedium),
                        Text(
                          'Actualizado el $legalUpdated',
                          style: text.labelMedium,
                        ),
                        Semantics(
                          button: true,
                          child: InkWell(
                            onTap: _printing ? null : _print,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 32),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.printer,
                                    size: 14,
                                    color: t.goldText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _printing ? 'Preparando…' : 'Imprimir',
                                    style: ramStyle(
                                      13,
                                      18,
                                      t.goldText,
                                      weight: 600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.line)),
                      ),
                      child: const SizedBox(width: double.infinity, height: 1),
                    ),
                    ..._blocks(context, doc.blocks),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _blocks(BuildContext context, List<LegalBlock> blocks) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final out = <Widget>[];
    for (final block in blocks) {
      switch (block) {
        case LegalH2(:final text, :final id):
          out.add(
            Padding(
              key: id == null ? null : _keyFor(id),
              padding: const EdgeInsets.only(top: 32, bottom: 12),
              child: Semantics(
                header: true,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          );
        case LegalH3(:final text):
          out.add(
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          );
        case LegalP(:final text):
          out.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _Rich(source: text),
            ),
          );
        case LegalUl(:final items):
          out.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 8,
                              right: 12,
                              top: 9,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: t.goldText,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(dimension: 5),
                            ),
                          ),
                          Expanded(child: _Rich(source: item)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        case LegalTable():
          out.add(_Table(table: block));
        case LegalNotice():
          out.add(const _Notice());
        case LegalFaq(:final question, :final answer):
          out.add(_FaqItem(question: question, answer: answer));
        case LegalTopicNav(:final topics):
          out.add(
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Semantics(
                container: true,
                label: 'Temas de ayuda',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (id, title) in topics)
                      _TopicChip(
                        label: title,
                        onTap: () => context.go('/ayuda#$id'),
                      ),
                  ],
                ),
              ),
            ),
          );
      }
    }
    // El estilo base del texto corrido.
    return [
      DefaultTextStyle.merge(
        style: text.bodyMedium?.copyWith(height: 1.6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: out,
        ),
      ),
    ];
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      link: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active ? t.ink : t.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: active ? t.ink : t.lineStrong),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: ramStyle(12, 16, active ? t.onInk : t.muted, weight: 600),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      link: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: t.lineStrong),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: ramStyle(RamType.small, 20, t.ink, weight: 500),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto con negrita, cursiva y enlaces internos.
class _Rich extends StatelessWidget {
  const _Rich({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final base = DefaultTextStyle.of(context).style;
    final spans = <InlineSpan>[];
    for (final s in parseLegalText(source)) {
      final to = s.to;
      if (to != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Semantics(
              link: true,
              child: InkWell(
                onTap: () => context.go(to),
                child: Text(
                  s.text,
                  style: base.copyWith(
                    color: t.goldText,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: t.goldText,
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: s.text,
            style: TextStyle(
              fontWeight: s.bold ? FontWeight.w700 : null,
              fontStyle: s.italic ? FontStyle.italic : null,
            ),
          ),
        );
      }
    }
    return Text.rich(TextSpan(children: spans));
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.goldSoft,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.goldText.withValues(alpha: 0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: prototypeNoticeLead,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: prototypeNoticeBody),
              ],
            ),
            style: text.bodySmall?.copyWith(color: t.ink, height: 1.6),
          ),
        ),
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.table});

  final LegalTable table;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final cols = table.headers.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, box) {
          // En pantallas estrechas la tabla se desplaza en horizontal.
          final width = math.max(box.maxWidth, 140.0 * cols);
          return Semantics(
            container: true,
            label: 'Tabla desplazable horizontalmente',
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                child: Table(
                  columnWidths: {
                    for (var i = 0; i < cols; i++)
                      i: FlexColumnWidth(
                        (i < table.flex.length ? table.flex[i] : 1).toDouble(),
                      ),
                  },
                  border: TableBorder(
                    horizontalInside: BorderSide(color: t.line),
                    bottom: BorderSide(color: t.line),
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: t.lineStrong, width: 2),
                        ),
                      ),
                      children: [
                        for (final h in table.headers)
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(h, style: text.labelLarge),
                          ),
                      ],
                    ),
                    for (final row in table.rows)
                      TableRow(
                        children: [
                          for (final cell in row)
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: DefaultTextStyle.merge(
                                style: const TextStyle(fontSize: 14),
                                child: _Rich(source: cell),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pregunta frecuente desplegable (`<details>` de React).
class _FaqItem extends StatefulWidget {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _open ? t.paper : t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                borderRadius: BorderRadius.circular(RamRadius.xl),
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            _open ? '−' : '+',
                            style: text.bodyMedium?.copyWith(color: t.goldText),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.question,
                            style: text.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_open)
              Padding(
                padding: const EdgeInsets.fromLTRB(36, 0, 16, 12),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: t.muted),
                  child: _Rich(source: widget.answer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
