import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';

/// Título de página con descripción y acciones (`PageHeader.tsx`). En
/// pantallas estrechas las acciones pasan debajo.
class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    this.description,
    this.actions,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final titleStyle = context.screenSize == ScreenSize.compact
        ? text.headlineSmall?.copyWith(fontSize: 25, height: 1.2)
        : text.headlineMedium;
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: titleStyle)),
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(
            description!,
            style: text.bodyMedium?.copyWith(color: text.bodySmall?.color),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: actions == null
          ? head
          : LayoutBuilder(
              builder: (context, c) => c.maxWidth < 640
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [head, const SizedBox(height: 12), actions!],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: head),
                        const SizedBox(width: 16),
                        actions!,
                      ],
                    ),
            ),
    );
  }
}
