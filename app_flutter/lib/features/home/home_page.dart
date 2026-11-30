import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/features/search/presentation/search_form.dart';

class _Fact {
  const _Fact(this.title, this.text);

  final String title;
  final String text;
}

const _facts = [
  _Fact(
    'Solo vuelos directos',
    'Sin escalas ni conexiones: la hora de llegada que ves es la real.',
  ),
  _Fact(
    'Tres tarifas por vuelo',
    'Basic, Light y Full: compara equipaje, cambios y reembolso antes de elegir.',
  ),
  _Fact(
    'Asientos reservados 15 minutos',
    'Mientras completas tus datos y el pago nadie más puede tomarlos.',
  ),
  _Fact(
    'Precio final desde el inicio',
    'Ves el desglose de tarifa e impuestos antes de pagar, siempre en dólares.',
  ),
];

class _Route {
  const _Route(this.from, this.to, this.fromCity, this.toCity);

  final String from;
  final String to;
  final String fromCity;
  final String toCity;
}

const _popularRoutes = [
  _Route('UIO', 'GYE', 'Quito', 'Guayaquil'),
  _Route('UIO', 'GPS', 'Quito', 'Galápagos'),
  _Route('GYE', 'LOH', 'Guayaquil', 'Loja'),
  _Route('BOG', 'MDE', 'Bogotá', 'Medellín'),
  _Route('LIM', 'CUZ', 'Lima', 'Cusco'),
  _Route('BOG', 'MIA', 'Bogotá', 'Miami'),
];

/// Inicio: buscador, rutas frecuentes y lo que distingue la compra (`HomePage`
/// de React).
class HomePage extends StatefulWidget {
  const HomePage({this.query = const {}, super.key});

  /// Parámetros de la URL, para volver con la búsqueda anterior.
  final Map<String, String> query;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Un atajo llena el formulario (no busca): la persona sigue eligiendo
  // fechas y pasajeros. El contador recrea el formulario con los aeropuertos.
  ({String origin, String destination, int n})? _shortcut;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final compact = context.screenSize == ScreenSize.compact;
    final wide = context.screenSize == ScreenSize.wide;

    return ColoredBox(
      color: t.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentWidth(
            maxWidth: 1152,
            child: Padding(
              padding: EdgeInsets.only(top: compact ? 32 : 48, bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '¿A dónde viajas?',
                      style: compact
                          ? text.headlineSmall?.copyWith(fontSize: 25)
                          : text.displaySmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Elige tu ruta y tus fechas. Verás el precio final en '
                      'dólares antes de pagar.',
                      style: text.bodyMedium?.copyWith(color: t.muted),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SearchForm(
                    key: ValueKey(_shortcut?.n ?? 0),
                    query: widget.query,
                    defaultOrigin: _shortcut?.origin,
                    defaultDestination: _shortcut?.destination,
                    focusSubmit: _shortcut != null,
                  ),
                ],
              ),
            ),
          ),
          ContentWidth(
            maxWidth: 1152,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Rutas frecuentes', style: text.titleLarge),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toca una ruta para llenar el buscador; después elige '
                    'fechas y pasajeros.',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, c) {
                      final columns = c.maxWidth >= 900
                          ? 3
                          : c.maxWidth >= 560
                          ? 2
                          : 1;
                      const gap = 8.0;
                      final width =
                          (c.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final route in _popularRoutes)
                            SizedBox(
                              width: width,
                              child: _RouteTile(
                                route: route,
                                onTap: () => setState(
                                  () => _shortcut = (
                                    origin: route.from,
                                    destination: route.to,
                                    n: (_shortcut?.n ?? 0) + 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: ContentWidth(
              maxWidth: 1152,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, c) {
                        final columns = wide || c.maxWidth >= 900
                            ? 4
                            : c.maxWidth >= 560
                            ? 2
                            : 1;
                        const gap = 24.0;
                        final width =
                            (c.maxWidth - gap * (columns - 1)) / columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: 24,
                          children: [
                            for (final fact in _facts)
                              SizedBox(
                                width: width,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(fact.title, style: text.titleMedium),
                                    const SizedBox(height: 4),
                                    Text(fact.text, style: text.bodySmall),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '¿Quieres saber cómo se forma el precio? Lee ',
                          style: text.bodySmall,
                        ),
                        InkWell(
                          onTap: () => context.go('/transparencia'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Transparencia de precios',
                              style: text.bodySmall?.copyWith(
                                color: t.goldText,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        Text('.', style: text.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteTile extends StatelessWidget {
  const _RouteTile({required this.route, required this.onTap});

  final _Route route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${route.fromCity} a ${route.toCity}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RamRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(RamRadius.lg),
                border: Border.all(color: t.line),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${route.fromCity} a ${route.toCity}',
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(LucideIcons.chevronRight, size: 16, color: t.muted),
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
