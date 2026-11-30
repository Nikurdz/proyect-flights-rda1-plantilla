import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/cards.dart';
import 'package:ram_alliance_app/features/checkout/presentation/card_fieldset.dart';
import 'package:ram_alliance_app/features/experiences/application/experiencias_providers.dart';
import 'package:ram_alliance_app/features/experiences/data/experiencias_repository.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

const _fallbackTypes = [
  IdentificacionFiscal(tipo: 'CEDULA', etiqueta: 'Cédula de identidad'),
  IdentificacionFiscal(tipo: 'RUC', etiqueta: 'RUC'),
  IdentificacionFiscal(tipo: 'PASAPORTE', etiqueta: 'Pasaporte'),
];

/// Reserva y pago de una experiencia (`ReservationForm.tsx`): fecha y
/// personas, datos, facturación y la tarjeta del pago **simulado** (solo viaja
/// un token). Reintentar el mismo pago reutiliza la `Idempotency-Key`.
class ReservationForm extends ConsumerStatefulWidget {
  const ReservationForm({
    required this.experiencia,
    required this.onReserved,
    this.onPriceChanged,
    this.card,
    super.key,
  });

  final ExperienciaView experiencia;
  final ValueChanged<ReservaExterna> onReserved;

  /// El servidor dijo que el precio cambió: la página recarga la experiencia.
  final VoidCallback? onPriceChanged;

  /// Para las pruebas.
  final CardFormController? card;

  @override
  ConsumerState<ReservationForm> createState() => _ReservationFormState();
}

class _ReservationFormState extends ConsumerState<ReservationForm> {
  late final CardFormController _card = widget.card ?? CardFormController();
  final _hora = TextEditingController();
  final _cantidad = TextEditingController(text: '1');
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _numero = TextEditingController();
  final _razon = TextEditingController();
  final _direccion = TextEditingController();
  var _fecha = '';
  String? _tipo;
  var _pais = 'EC';
  var _submitted = false;
  var _paying = false;
  String? _taxError;
  Object? _error;

  // Una Idempotency-Key por intento de pago: reintentar el MISMO pedido tras un
  // fallo de red la reutiliza (no puede cobrar dos veces); un pedido distinto,
  // o un resultado ya guardado bajo ella, estrena una.
  String _key = generateUuid();
  var _signature = '';

  @override
  void initState() {
    super.initState();
    // Nombre y correo del cliente se conocen: se ofrecen sin pisar lo escrito.
    ref.listenManual(perfilProvider, (_, next) {
      final p = next.value;
      if (p == null) return;
      if (_nombre.text.isEmpty) {
        _nombre.text = '${p.nombres} ${p.apellidos}'.trim();
      }
      if (_correo.text.isEmpty) _correo.text = p.correo;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    for (final c in [
      _hora,
      _cantidad,
      _nombre,
      _correo,
      _numero,
      _razon,
      _direccion,
    ]) {
      c.dispose();
    }
    if (widget.card == null) _card.dispose();
    super.dispose();
  }

  ReservaDraft _draft(String tipo) => ReservaDraft(
    fecha: _fecha,
    hora: _hora.text,
    cantidad: _cantidad.text,
    nombre: _nombre.text,
    correo: _correo.text,
    tipoIdentificacion: tipo,
    numeroIdentificacion: _numero.text,
    razonSocial: _razon.text,
    direccion: _direccion.text,
    pais: _pais,
  );

  Future<void> _pay(List<IdentificacionFiscal> tipos, String tipo) async {
    _card.touchAll();
    setState(() {
      _submitted = true;
      _taxError = null;
    });
    final draft = _draft(tipo);
    if (validateReserva(draft).isNotEmpty) return;
    final choice = _card.choice;
    if (choice == null) return;
    final patron = tipos.where((t) => t.tipo == tipo).firstOrNull?.patron;
    final taxProblem = validateTaxId(draft.numeroIdentificacion.trim(), patron);
    if (taxProblem != null) {
      setState(() => _taxError = taxProblem);
      return;
    }
    if (_paying) return;

    final request = ReservaRequest(
      fecha: draft.fecha,
      hora: draft.hora.trim(),
      cantidad: int.parse(draft.cantidad.trim()),
      nombre: draft.nombre.trim(),
      correo: draft.correo.trim(),
      tipoIdentificacion: tipo,
      numeroIdentificacion: draft.numeroIdentificacion.trim(),
      razonSocial: draft.razonSocial.trim(),
      direccion: draft.direccion.trim(),
      pais: draft.pais,
      token: choice.token,
      marca: choice.marca.code,
    );
    if (request.signature != _signature) {
      _key = generateUuid();
      _signature = request.signature;
    }

    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      // Comprar necesita una sesión: la de un cliente o, si no hay (o venció),
      // la de un invitado.
      await ensureSession(ref);
      final reserva = await ref
          .read(experienciasRepositoryProvider)
          .reservar(widget.experiencia.id, request, idempotencyKey: _key);
      // De la tarjeta no se conserva nada.
      _card.wipe();
      widget.onReserved(reserva);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
      if (consumesKey(error)) {
        _key = generateUuid();
        _signature = '';
      }
      if (error is ProblemDetails && error.code == 'PRICE_CHANGED') {
        widget.onPriceChanged?.call();
      }
      _card.cvv.clear();
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final mercado = ref.watch(mercadoProvider('ec')).value;
    final tipos = mercado != null && mercado.identificacionesFiscales.isNotEmpty
        ? mercado.identificacionesFiscales
        : _fallbackTypes;
    final tipo = _tipo != null && tipos.any((x) => x.tipo == _tipo)
        ? _tipo!
        : tipos.first.tipo;

    final errors = _submitted
        ? validateReserva(_draft(tipo))
        : const <String, String>{};
    void refresh([Object? _]) => setState(() {});

    final cantidad = int.tryParse(_cantidad.text.trim());
    final total = cantidad != null && cantidad >= 1 && cantidad <= maxPersonas
        ? totalEstimado(widget.experiencia.precio, cantidad)
        : null;
    final precio = widget.experiencia.precio;

    Widget legend(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        header: true,
        child: Text(label, style: text.titleLarge),
      ),
    );

    return Semantics(
      container: true,
      label: 'Reservar experiencia',
      child: RamCard(
        padding: const EdgeInsets.all(24),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                ProblemAlert(
                  error: _error!,
                  message: reservaErrorMessage(_error),
                  title: 'No se pudo completar la reserva',
                ),
                const SizedBox(height: 32),
              ],
              legend('1. Fecha y personas'),
              FormRow(
                breakpoint: 560,
                children: [
                  RamDateField(
                    label: 'Fecha',
                    fieldKey: const ValueKey('res-fecha'),
                    value: _fecha,
                    min: todayEcuador(),
                    errorText: errors['fecha'],
                    onChanged: (v) => setState(() => _fecha = v),
                  ),
                  RamTextField(
                    label: 'Hora (opcional)',
                    fieldKey: const ValueKey('res-hora'),
                    controller: _hora,
                    hint: '10:30',
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9:]')),
                      LengthLimitingTextInputFormatter(5),
                    ],
                    helper: 'Formato 24 horas, HH:MM.',
                    errorText: errors['hora'],
                    onChanged: refresh,
                  ),
                  RamTextField(
                    label: 'Personas',
                    fieldKey: const ValueKey('res-cantidad'),
                    controller: _cantidad,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                    ],
                    errorText: errors['cantidad'],
                    onChanged: refresh,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              legend('2. Tus datos'),
              FormRow(
                children: [
                  RamTextField(
                    label: 'Nombre completo',
                    fieldKey: const ValueKey('res-nombre'),
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    errorText: errors['nombre'],
                    onChanged: refresh,
                  ),
                  RamTextField(
                    label: 'Correo electrónico',
                    fieldKey: const ValueKey('res-correo'),
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    helper: 'Aquí enviaremos la confirmación.',
                    errorText: errors['correo'],
                    onChanged: refresh,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              legend('3. Datos de facturación'),
              FormRow(
                children: [
                  RamDropdown<String>(
                    label: 'Tipo de identificación',
                    value: tipo,
                    items: {
                      for (final x in tipos)
                        x.tipo: x.etiqueta.isEmpty ? x.tipo : x.etiqueta,
                    },
                    errorText: errors['tipoIdentificacion'],
                    onChanged: (v) => setState(() => _tipo = v),
                  ),
                  RamTextField(
                    label: 'Número de identificación',
                    fieldKey: const ValueKey('res-numero'),
                    controller: _numero,
                    hint: '1790012345001',
                    errorText: errors['numeroIdentificacion'] ?? _taxError,
                    onChanged: (_) => setState(() => _taxError = null),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RamTextField(
                label: 'Nombre o razón social',
                fieldKey: const ValueKey('res-razon'),
                controller: _razon,
                autofillHints: const [AutofillHints.organizationName],
                errorText: errors['razonSocial'],
                onChanged: refresh,
              ),
              const SizedBox(height: 16),
              FormRow(
                flexes: const [2, 1],
                children: [
                  RamTextField(
                    label: 'Dirección fiscal',
                    fieldKey: const ValueKey('res-direccion'),
                    controller: _direccion,
                    autofillHints: const [AutofillHints.fullStreetAddress],
                    errorText: errors['direccion'],
                    onChanged: refresh,
                  ),
                  RamDropdown<String>(
                    label: 'País',
                    value: _pais,
                    items: paisesFiscales,
                    errorText: errors['pais'],
                    onChanged: (v) => setState(() => _pais = v),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              CardFieldset(card: _card),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 16,
                    spacing: 16,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total estimado', style: text.bodySmall),
                            if (total != null)
                              MoneyText(
                                amount: total.monto,
                                currency: total.moneda,
                                size: MoneySize.xxl,
                              )
                            else
                              Text(
                                'Indica cuántas personas.',
                                style: text.bodySmall,
                              ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                MoneyText(
                                  amount: precio.monto,
                                  currency: precio.moneda,
                                  size: MoneySize.sm,
                                  color: t.muted,
                                ),
                                Text(
                                  ' por persona. El detalle con IVA está en '
                                  'la factura.',
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      RamButton(
                        label: _paying ? 'Procesando…' : 'Pagar y reservar',
                        icon: _paying ? null : LucideIcons.lock,
                        variant: RamButtonVariant.accent,
                        loading: _paying,
                        onPressed: () => _pay(tipos, tipo),
                      ),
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
