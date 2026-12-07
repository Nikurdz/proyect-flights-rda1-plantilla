import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/checkout/domain/cards.dart';

/// Estado de los campos de la tarjeta (simulada). El número escrito solo vive
/// aquí, en el dispositivo: reconoce la marca y elige el token del gateway; no
/// se envía, guarda ni registra.
class CardFormController extends ChangeNotifier {
  CardFormController() {
    for (final c in [number, holder, expiry, cvv]) {
      c.addListener(notifyListeners);
    }
  }

  final number = TextEditingController();
  final holder = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  final _touched = <String>{};

  DetectedBrand get brand => detectBrand(number.text);

  /// Hora de referencia para el vencimiento (las pruebas la fijan).
  DateTime Function() now = DateTime.now;

  CardErrors get errors => validateCard(
    number: number.text,
    holder: holder.text,
    expiry: expiry.text,
    cvv: cvv.text,
    now: now(),
  );

  bool get valid => errors.isEmpty;

  String? visibleError(String field) =>
      _touched.contains(field) ? errors[field] : null;

  void touch(String field) {
    if (_touched.add(field)) notifyListeners();
  }

  void touchAll() {
    _touched.addAll(const ['number', 'holder', 'expiry', 'cvv']);
    notifyListeners();
  }

  /// El token del gateway del número escrito, o `null` si no es válido o la
  /// marca no se vende.
  GatewayChoice? get choice => valid ? resolveGatewayChoice(number.text) : null;

  /// Rellena con un número de prueba sin pisar lo que ya se escribió.
  void fillTest(String value) {
    number.text = formatCardNumber(value);
    if (holder.text.isEmpty) holder.text = 'PRUEBA RAM';
    if (expiry.text.isEmpty) {
      final year = (now().year + 3) % 100;
      expiry.text = '12/${year.toString().padLeft(2, '0')}';
    }
    if (cvv.text.isEmpty) {
      cvv.text = detectBrand(value).brand == CardBrand.amex ? '1234' : '123';
    }
    _touched.clear();
    notifyListeners();
  }

  /// Borra la tarjeta tras pagar: nada de ella se conserva.
  void wipe() {
    number.clear();
    holder.clear();
    expiry.clear();
    cvv.clear();
  }

  @override
  void dispose() {
    number.dispose();
    holder.dispose();
    expiry.dispose();
    cvv.dispose();
    super.dispose();
  }
}

/// Marca de tarjeta como placa con su nombre.
class CardBrandBadge extends StatelessWidget {
  const CardBrandBadge({required this.brand, this.active = true, super.key});

  final CardBrand? brand;
  final bool active;

  static const Map<CardBrand, String> _labels = {
    CardBrand.visa: 'VISA',
    CardBrand.mastercard: 'MC',
    CardBrand.amex: 'AMEX',
    CardBrand.diners: 'DINERS',
  };

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    if (brand == null) return const SizedBox.shrink();
    return Semantics(
      label: brandNames[brand],
      child: ExcludeSemantics(
        child: Opacity(
          opacity: active ? 1 : 0.45,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: active ? t.goldText : t.lineStrong),
              color: t.surface,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Text(
                _labels[brand]!,
                style: ramStyle(11, 14, t.ink, weight: 700, letterSpacing: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Campos de la tarjeta del gateway simulado: número, titular, vencimiento y
/// código, más lo que añada el paso (las cuotas) y, si la compilación lo
/// pide, las tarjetas de prueba.
class CardFieldset extends ConsumerStatefulWidget {
  const CardFieldset({required this.card, this.extra, super.key});

  final CardFormController card;
  final Widget? extra;

  @override
  ConsumerState<CardFieldset> createState() => _CardFieldsetState();
}

class _CardFieldsetState extends ConsumerState<CardFieldset> {
  var _showTests = false;

  @override
  void initState() {
    super.initState();
    widget.card.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(CardFieldset old) {
    super.didUpdateWidget(old);
    if (old.card != widget.card) {
      old.card.removeListener(_rebuild);
      widget.card.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.card.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final card = widget.card;
    final brand = card.brand;
    final testCards = ref.watch(appConfigProvider).showTestCards;
    final cvvMax = cvvLength(brand);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Pago con tarjeta', style: text.titleLarge),
              ),
            ),
            Wrap(
              spacing: 4,
              children: [
                for (final b in acceptedBrands)
                  CardBrandBadge(
                    brand: b,
                    active: brand.isNone || brand.brand == b,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.goldSoft,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(color: t.goldText.withValues(alpha: 0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(LucideIcons.info, size: 16, color: t.goldText),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Pago de prueba: no se cobra ni se guardan los datos de tu tarjeta. ',
                          style: text.bodySmall?.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: 'Puedes escribir cualquier número de tarjeta válido.',
                          style: text.bodySmall?.copyWith(color: t.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _Blur(
          card: card,
          field: 'number',
          child: RamTextField(
            label: 'Número de tarjeta',
            controller: card.number,
            hint: '0000 0000 0000 0000',
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.creditCardNumber],
            helper: brand.brand != null
                ? 'Tarjeta ${brandNames[brand.brand]}'
                : null,
            errorText: card.visibleError('number'),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: CardBrandBadge(brand: brand.brand),
            ),
            fieldKey: const ValueKey('card-number'),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9 ]')),
              TextInputFormatter.withFunction((old, value) {
                final f = formatCardNumber(value.text);
                return TextEditingValue(
                  text: f,
                  selection: TextSelection.collapsed(offset: f.length),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Blur(
          card: card,
          field: 'holder',
          child: RamTextField(
            label: 'Nombre en la tarjeta',
            controller: card.holder,
            hint: 'Como aparece en la tarjeta',
            autofillHints: const [AutofillHints.creditCardName],
            textCapitalization: TextCapitalization.characters,
            errorText: card.visibleError('holder'),
            fieldKey: const ValueKey('card-holder'),
            inputFormatters: [
              TextInputFormatter.withFunction(
                (old, value) => value.copyWith(text: value.text.toUpperCase()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FormRow(
          breakpoint: 0,
          children: [
            _Blur(
              card: card,
              field: 'expiry',
              child: RamTextField(
                label: 'Vencimiento',
                controller: card.expiry,
                hint: 'MM/AA',
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardExpirationDate],
                errorText: card.visibleError('expiry'),
                fieldKey: const ValueKey('card-expiry'),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9/]')),
                  TextInputFormatter.withFunction((old, value) {
                    final f = formatExpiry(value.text);
                    return TextEditingValue(
                      text: f,
                      selection: TextSelection.collapsed(offset: f.length),
                    );
                  }),
                ],
              ),
            ),
            _Blur(
              card: card,
              field: 'cvv',
              child: RamTextField(
                label: 'Código de seguridad',
                controller: card.cvv,
                hint: '•' * cvvMax,
                obscureText: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardSecurityCode],
                prefixIcon: const Icon(LucideIcons.lock, size: 16),
                errorText: card.visibleError('cvv'),
                fieldKey: const ValueKey('card-cvv'),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(cvvMax),
                ],
              ),
            ),
          ],
        ),
        if (widget.extra != null) ...[
          const SizedBox(height: 16),
          widget.extra!,
        ],
        if (testCards) ...[
          const SizedBox(height: 16),
          _TestCards(
            expanded: _showTests,
            onToggle: () => setState(() => _showTests = !_showTests),
            onFill: card.fillTest,
          ),
        ],
      ],
    );
  }
}

class _TestCards extends StatelessWidget {
  const _TestCards({
    required this.expanded,
    required this.onToggle,
    required this.onFill,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onFill;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.paper,
        borderRadius: BorderRadius.circular(RamRadius.lg),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              expanded: expanded,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    expanded
                        ? 'Ocultar tarjetas de prueba'
                        : 'Ver tarjetas de prueba',
                    style: text.bodySmall?.copyWith(
                      color: t.goldText,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              Text(
                'Números que se aprueban (toca uno para rellenar):',
                style: text.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in approvedTestNumbers)
                    _TestChip(
                      onTap: () => onFill(entry.number),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CardBrandBadge(brand: entry.brand),
                          const SizedBox(width: 8),
                          Text(
                            formatCardNumber(entry.number),
                            style: numStyle(ramStyle(12, 16, t.ink)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Números que simulan un problema:', style: text.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in testNumbers)
                    _TestChip(
                      danger: true,
                      onTap: () => onFill(entry.number),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatCardNumber(entry.number),
                            style: numStyle(ramStyle(12, 16, t.ink)),
                          ),
                          Text(entry.label, style: ramStyle(12, 16, t.muted)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TestChip extends StatelessWidget {
  const _TestChip({
    required this.child,
    required this.onTap,
    this.danger = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RamRadius.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(
              color: danger ? t.danger.withValues(alpha: 0.4) : t.lineStrong,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Marca el campo como «tocado» al perder el foco, para mostrar su error solo
/// después de que la persona pasó por él.
class _Blur extends StatelessWidget {
  const _Blur({required this.card, required this.field, required this.child});

  final CardFormController card;
  final String field;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) {
      if (!focused) card.touch(field);
    },
    child: child,
  );
}
