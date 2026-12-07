import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/data/admin_repository.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_validation.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/search/application/catalog_providers.dart';

/// Zonas horarias frecuentes (IANA); el campo acepta cualquiera válida.
const _timeZones = [
  Suggestion('America/Guayaquil', hint: 'Ecuador continental'),
  Suggestion('Pacific/Galapagos', hint: 'Galápagos'),
  Suggestion('America/Bogota', hint: 'Colombia'),
  Suggestion('America/Lima', hint: 'Perú'),
  Suggestion('America/Santiago', hint: 'Chile'),
  Suggestion('America/Argentina/Buenos_Aires', hint: 'Argentina'),
  Suggestion('America/Sao_Paulo', hint: 'Brasil'),
  Suggestion('America/Panama', hint: 'Panamá'),
  Suggestion('America/New_York', hint: 'Miami'),
  Suggestion('Europe/Madrid', hint: 'España'),
];

const _debounce = Duration(milliseconds: 350);

/// Catálogo de aeropuertos: lista y alta (`AdminAirportsPage.tsx`). Un
/// aeropuerto creado no se edita ni se borra, porque los vuelos lo referencian.
class AdminAirportsPage extends ConsumerStatefulWidget {
  const AdminAirportsPage({super.key});

  @override
  ConsumerState<AdminAirportsPage> createState() => _AdminAirportsPageState();
}

class _AdminAirportsPageState extends ConsumerState<AdminAirportsPage> {
  final _q = TextEditingController();
  final _pais = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _q.addListener(_schedule);
    _pais.addListener(_schedule);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _q.dispose();
    _pais.dispose();
    super.dispose();
  }

  /// Espera a que se deje de escribir antes de buscar.
  void _schedule() {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      if (!mounted) return;
      final pais = _pais.text.trim().toUpperCase();
      ref
          .read(adminAirportQueryProvider.notifier)
          .search(
            q: _q.text.trim(),
            pais: RegExp(r'^[A-Z]{2}$').hasMatch(pais) ? pais : '',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(adminAirportQueryProvider);
    final result = ref.watch(adminAirportsProvider);
    final data = result.value;
    final items = data?.items ?? const <AdminAeropuerto>[];
    final total = data?.total ?? 0;
    final pages = (total / AdminRepository.airportsPageSize).ceil().clamp(
      1,
      1 << 30,
    );
    final text = Theme.of(context).textTheme;
    final countries = <String, String>{
      'EC': 'Ecuador',
      for (final a in items) a.pais: a.paisNombre,
    };

    return AdminPage(
      route: '/admin/aeropuertos',
      description:
          'Códigos disponibles para crear vuelos. Un aeropuerto creado no se '
          'puede editar ni borrar.',
      actions: RamButton(
        label: 'Nuevo aeropuerto',
        icon: LucideIcons.planeTakeoff,
        variant: RamButtonVariant.accent,
        onPressed: () => showAdminDialog<void>(
          context,
          (_) => _CreateAirportDialog(
            onCreated: (iata) => showAdminToast(
              context,
              'Aeropuerto $iata creado. Ya puedes crear vuelos desde y hacia '
              'él.',
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.ram.surface,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: context.ram.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FormRow(
                breakpoint: 560,
                flexes: const [3, 1],
                children: [
                  RamSuggestField(
                    fieldKey: const ValueKey('airports-q'),
                    label: 'Buscar',
                    hint: 'Código, ciudad o aeropuerto',
                    controller: _q,
                    suggestions: [
                      for (final a in items) ...[
                        Suggestion(a.iata, hint: a.ciudad),
                        Suggestion(a.ciudad),
                      ],
                    ],
                  ),
                  RamSuggestField(
                    fieldKey: const ValueKey('airports-pais'),
                    label: 'País',
                    hint: 'Ej. EC',
                    helper: 'Código de 2 letras.',
                    maxLength: 2,
                    controller: _pais,
                    textCapitalization: TextCapitalization.characters,
                    suggestions: [
                      for (final e in countries.entries)
                        Suggestion(e.key, hint: e.value),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (result.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: result.error!,
                onRetry: () => ref.invalidate(adminAirportsProvider),
              ),
            ),
          if (data == null && !result.hasError)
            const ListSkeleton(label: 'Cargando aeropuertos')
          else if (data != null && items.isEmpty)
            const EmptyState(
              icon: LucideIcons.mapPin,
              title: 'No hay aeropuertos con estos filtros',
              description: 'Cambia la búsqueda o el país.',
            )
          else if (data != null)
            AdminList<AdminAeropuerto>(
              label: 'Aeropuertos del catálogo',
              minTableWidth: 760,
              columns: const [
                AdminColumn('Código'),
                AdminColumn('Ciudad', flex: 1.4),
                AdminColumn('Aeropuerto', flex: 2),
                AdminColumn('País', flex: 1.4),
                AdminColumn('Zona horaria', flex: 2),
                AdminColumn('Vuelos', end: true),
              ],
              items: items,
              cells: (context, a) => [
                Text(a.iata, style: numStyle(text.labelLarge!)),
                Text(a.ciudad),
                Text(a.nombre),
                Text('${a.paisNombre} (${a.pais})', style: text.bodySmall),
                Text(a.zonaHoraria, style: text.bodySmall),
                Text('${a.vuelos}', style: numStyle(text.bodyMedium!)),
              ],
              card: (context, a) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(a.iata, style: numStyle(text.titleMedium!)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(a.ciudad, style: text.labelLarge)),
                      Text('${a.vuelos} vuelos', style: text.bodySmall),
                    ],
                  ),
                  Text(a.nombre),
                  const SizedBox(height: 4),
                  Text(
                    '${a.paisNombre} (${a.pais}) · ${a.zonaHoraria}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Semantics(
              container: true,
              label: 'Paginación de aeropuertos',
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    '$total aeropuerto(s) · página ${data?.pagina ?? query.pagina} '
                    'de $pages',
                    style: text.bodySmall,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RamButton(
                        label: 'Anterior',
                        variant: RamButtonVariant.secondary,
                        onPressed: query.pagina <= 1
                            ? null
                            : () => ref
                                  .read(adminAirportQueryProvider.notifier)
                                  .goTo(query.pagina - 1),
                      ),
                      const SizedBox(width: 8),
                      RamButton(
                        label: 'Siguiente',
                        variant: RamButtonVariant.secondary,
                        onPressed: query.pagina >= pages
                            ? null
                            : () => ref
                                  .read(adminAirportQueryProvider.notifier)
                                  .goTo(query.pagina + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alta de un aeropuerto en dos pasos: el formulario y la confirmación.
class _CreateAirportDialog extends ConsumerStatefulWidget {
  const _CreateAirportDialog({required this.onCreated});

  final ValueChanged<String> onCreated;

  @override
  ConsumerState<_CreateAirportDialog> createState() =>
      _CreateAirportDialogState();
}

class _CreateAirportDialogState extends ConsumerState<_CreateAirportDialog> {
  final _iata = TextEditingController();
  final _ciudad = TextEditingController();
  final _nombre = TextEditingController();
  final _pais = TextEditingController(text: 'EC');
  final _paisNombre = TextEditingController(text: 'Ecuador');
  final _zona = TextEditingController(text: 'America/Guayaquil');
  var _submitted = false;

  List<TextEditingController> get _all => [
    _iata,
    _ciudad,
    _nombre,
    _pais,
    _paisNombre,
    _zona,
  ];

  @override
  void initState() {
    super.initState();
    for (final c in _all) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  AirportDraft get _draft => AirportDraft(
    iata: _iata.text,
    ciudad: _ciudad.text,
    nombre: _nombre.text,
    pais: _pais.text,
    paisNombre: _paisNombre.text,
    zonaHoraria: _zona.text,
  );

  Future<void> _review() async {
    setState(() => _submitted = true);
    if (validateAirport(_draft).isNotEmpty) return;
    final d = _draft.normalized;
    late final AdminAeropuerto created;
    final done = await showAdminConfirm(
      context,
      title: 'Confirmar nuevo aeropuerto',
      confirmLabel: 'Crear aeropuerto',
      errorContext: AdminContext.crearAeropuerto,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              LabeledValue.text('Código', d.iata, mono: true),
              LabeledValue.text('Ciudad', d.ciudad),
              LabeledValue.text('Aeropuerto', d.nombre),
              LabeledValue.text('País', '${d.paisNombre} (${d.pais})'),
              LabeledValue.text('Zona horaria', d.zonaHoraria),
            ],
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => DecoratedBox(
              decoration: BoxDecoration(
                color: context.ram.warningSoft,
                borderRadius: BorderRadius.circular(RamRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Una vez creado, este código no se podrá borrar ni editar '
                  'desde la web, porque los vuelos lo referencian. Revisa que '
                  'sea correcto.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.ram.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      onConfirm: () async {
        created = await ref.read(adminRepositoryProvider).crearAeropuerto(d);
      },
    );
    if (!done) return;
    ref
      ..invalidate(adminAirportsProvider)
      ..invalidate(localidadesProvider);
    widget.onCreated(created.iata);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted ? validateAirport(_draft) : <String, String>{};
    return AdminDialogFrame(
      title: 'Nuevo aeropuerto',
      description:
          'Agrega un código al catálogo para poder crear vuelos desde y hacia '
          'él.',
      maxWidth: 680,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        RamButton(label: 'Revisar y continuar', onPressed: _review),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormRow(
            breakpoint: 520,
            flexes: const [1, 2],
            children: [
              RamTextField(
                fieldKey: const ValueKey('airport-iata'),
                label: 'Código IATA',
                helper: '3 letras.',
                maxLength: 3,
                controller: _iata,
                textCapitalization: TextCapitalization.characters,
                errorText: errors['iata'],
              ),
              RamTextField(
                fieldKey: const ValueKey('airport-ciudad'),
                label: 'Ciudad',
                controller: _ciudad,
                errorText: errors['ciudad'],
              ),
            ],
          ),
          const SizedBox(height: 16),
          RamTextField(
            fieldKey: const ValueKey('airport-nombre'),
            label: 'Nombre del aeropuerto',
            controller: _nombre,
            errorText: errors['nombre'],
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            flexes: const [1, 2],
            children: [
              RamTextField(
                fieldKey: const ValueKey('airport-pais'),
                label: 'País (código)',
                helper: '2 letras (ISO).',
                maxLength: 2,
                controller: _pais,
                textCapitalization: TextCapitalization.characters,
                errorText: errors['pais'],
              ),
              RamTextField(
                fieldKey: const ValueKey('airport-pais-nombre'),
                label: 'Nombre del país',
                controller: _paisNombre,
                errorText: errors['paisNombre'],
              ),
            ],
          ),
          const SizedBox(height: 16),
          RamSuggestField(
            fieldKey: const ValueKey('airport-zona'),
            label: 'Zona horaria',
            helper:
                'Zona IANA. Ecuador continental: America/Guayaquil; '
                'Galápagos: Pacific/Galapagos.',
            controller: _zona,
            suggestions: _timeZones,
            errorText: errors['zonaHoraria'],
          ),
        ],
      ),
    );
  }
}
