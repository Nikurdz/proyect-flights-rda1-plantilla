import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_check_row.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/account/domain/registration_rules.dart';
import 'package:ram_alliance_app/features/account/login_page.dart';
import 'package:ram_alliance_app/features/account/presentation/auth_shell.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

class _Created {
  const _Created({
    required this.nombres,
    required this.signedIn,
    required this.linked,
  });

  final String nombres;
  final bool signedIn;
  final bool linked;
}

/// Crear cuenta (`RegisterPage.tsx`). Tras registrar, inicia sesión sola y, si
/// la persona acababa de comprar como invitada, agrega ese viaje a la cuenta.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({this.query = const {}, super.key});

  /// `next` (a dónde seguir) y, opcionalmente, `correo`, `nombres` y
  /// `apellidos` para adelantar el formulario.
  final Map<String, String> query;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  late final _correo = TextEditingController(text: widget.query['correo']);
  late final _nombres = TextEditingController(text: widget.query['nombres']);
  late final _apellidos = TextEditingController(
    text: widget.query['apellidos'],
  );
  final _telefono = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  var _fecha = '';
  var _acepta = false;
  var _marketing = false;
  var _showPassword = false;
  var _submitted = false;
  var _submitting = false;
  Object? _submitError;
  _Created? _created;

  String get _next => safeInternalPath(widget.query['next']) ?? '/';

  @override
  void dispose() {
    for (final c in [
      _correo,
      _nombres,
      _apellidos,
      _telefono,
      _contrasena,
      _confirmacion,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  RegistrationDraft get _draft => RegistrationDraft(
    correo: _correo.text,
    contrasena: _contrasena.text,
    confirmacion: _confirmacion.text,
    nombres: _nombres.text,
    apellidos: _apellidos.text,
    fechaNacimiento: _fecha,
    telefono: _telefono.text,
    aceptaTerminos: _acepta,
    consentimientoMarketing: _marketing,
  );

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _submitError = null;
    });
    final draft = _draft;
    if (validateRegistration(draft).isNotEmpty) return;
    setState(() => _submitting = true);
    try {
      await ref.read(accountRepositoryProvider).registrar(draft);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _submitError = error;
          _submitting = false;
        });
      }
      return;
    }

    // El viaje recién comprado como invitado se lee antes de iniciar sesión,
    // porque una sesión nueva olvida la última orden.
    final pending = ref.read(lastOrderProvider);

    // La cuenta ya existe: iniciar sesión enseguida es una comodidad, así que
    // un fallo aquí no es un error.
    var signedIn = false;
    try {
      await ref
          .read(sessionProvider.notifier)
          .login(draft.correo.trim(), draft.contrasena);
      ref.read(lastOrderProvider.notifier).save(null);
      signedIn = true;
    } on ProblemDetails {
      signedIn = false;
    }

    // Conserva ese viaje: lo agrega a la nueva cuenta para verlo en «Mis viajes».
    var linked = false;
    final surname = pending?.pasajeros.firstOrNull?.apellidos ?? '';
    if (signedIn && pending != null && surname.isNotEmpty) {
      try {
        await ref
            .read(ordersRepositoryProvider)
            .vincular(numero: pending.numeroOrden, apellido: surname);
        linked = true;
      } on Object {
        // No bloquea: el viaje se puede agregar después desde «Mis viajes».
      }
    }
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _created = _Created(
        nombres: draft.nombres.trim(),
        signedIn: signedIn,
        linked: linked,
      );
    });
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Cuenta creada. ${signedIn ? 'Ya iniciaste sesión.' : 'Inicia sesión para continuar.'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final created = _created;
    if (created != null) return _Done(created: created, next: _next);

    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final errors = _submitted
        ? validateRegistration(_draft)
        : const <String, String>{};
    void refresh([Object? _]) {
      if (_submitted) setState(() {});
    }

    final next = _next;
    return AuthShell(
      title: 'Crear cuenta',
      subtitle:
          'Guarda tus viajes y compra más rápido. Crear una cuenta es '
          'gratis.',
      wide: true,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_submitError != null) ...[
              ProblemAlert(
                error: _submitError!,
                title: 'No pudimos crear tu cuenta',
              ),
              const SizedBox(height: 24),
            ],
            FormRow(
              children: [
                RamTextField(
                  label: 'Nombres',
                  fieldKey: const ValueKey('reg-nombres'),
                  controller: _nombres,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.givenName],
                  prefixIcon: const Icon(LucideIcons.user, size: 16),
                  errorText: errors['nombres'],
                  onChanged: refresh,
                ),
                RamTextField(
                  label: 'Apellidos',
                  fieldKey: const ValueKey('reg-apellidos'),
                  controller: _apellidos,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.familyName],
                  prefixIcon: const Icon(LucideIcons.user, size: 16),
                  errorText: errors['apellidos'],
                  onChanged: refresh,
                ),
              ],
            ),
            const SizedBox(height: 20),
            RamTextField(
              label: 'Correo electrónico',
              fieldKey: const ValueKey('reg-correo'),
              controller: _correo,
              hint: 'nombre@ejemplo.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              prefixIcon: const Icon(LucideIcons.mail, size: 16),
              errorText: errors['correo'],
              onChanged: refresh,
            ),
            const SizedBox(height: 20),
            FormRow(
              children: [
                RamDateField(
                  label: 'Fecha de nacimiento',
                  fieldKey: const ValueKey('reg-fecha'),
                  value: _fecha,
                  max: todayEcuador(),
                  helper:
                      'La pedimos para confirmar que eres mayor de 18 '
                      'años, requisito para crear una cuenta.',
                  errorText: errors['fechaNacimiento'],
                  onChanged: (value) => setState(() => _fecha = value),
                ),
                RamTextField(
                  label: 'Teléfono (opcional)',
                  fieldKey: const ValueKey('reg-telefono'),
                  controller: _telefono,
                  hint: '+593999999999',
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  prefixIcon: const Icon(LucideIcons.phone, size: 16),
                  helper:
                      'Incluye el código de país, por ejemplo +593 para '
                      'Ecuador.',
                  errorText: errors['telefono'],
                  onChanged: refresh,
                ),
              ],
            ),
            const SizedBox(height: 20),
            FormRow(
              children: [
                RamTextField(
                  label: 'Contraseña',
                  fieldKey: const ValueKey('reg-contrasena'),
                  controller: _contrasena,
                  obscureText: !_showPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  prefixIcon: const Icon(LucideIcons.lock, size: 16),
                  helper: 'Mínimo 10 caracteres, con una letra y un número.',
                  errorText: errors['contrasena'],
                  onChanged: refresh,
                ),
                RamTextField(
                  label: 'Repite la contraseña',
                  fieldKey: const ValueKey('reg-confirmacion'),
                  controller: _confirmacion,
                  obscureText: !_showPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  prefixIcon: const Icon(LucideIcons.lock, size: 16),
                  errorText: errors['confirmacion'],
                  onChanged: refresh,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: ShowPasswordToggle(
                shown: _showPassword,
                label: 'contraseñas',
                onTap: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.paper,
                borderRadius: BorderRadius.circular(RamRadius.xl),
                border: Border.all(color: t.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    RamCheckRow(
                      value: _acepta,
                      errorText: errors['aceptaTerminos'],
                      onChanged: (v) => setState(() => _acepta = v),
                      label: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Acepto los '),
                            _link(context, 'Términos de uso', '/terminos'),
                            const TextSpan(text: ' y la '),
                            _link(
                              context,
                              'Política de privacidad',
                              '/privacidad',
                            ),
                            const TextSpan(text: '. *'),
                          ],
                        ),
                      ),
                    ),
                    RamCheckRow(
                      value: _marketing,
                      onChanged: (v) => setState(() => _marketing = v),
                      label: const Text(
                        'Quiero recibir ofertas y novedades por correo '
                        '(opcional; lo puedes cambiar cuando quieras).',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            RamButton(
              label: 'Crear cuenta',
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: t.line)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Row(
                  children: [
                    Text('¿Ya tienes cuenta? ', style: text.bodySmall),
                    InlineLink(
                      label: 'Iniciar sesión',
                      onTap: () => context.go(
                        next == '/'
                            ? '/login'
                            : '/login?next=${Uri.encodeComponent(next)}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Un enlace dentro del texto de una casilla. Se abre en la misma pila (en
  /// web no hay «pestaña nueva» dentro de la app).
  InlineSpan _link(BuildContext context, String label, String to) {
    final t = context.ram;
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: InkWell(
        onTap: () => context.push(to),
        child: Text(
          label,
          style: TextStyle(
            color: t.goldText,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: t.goldText,
          ),
        ),
      ),
    );
  }
}

/// «Tu cuenta está lista».
class _Done extends StatelessWidget {
  const _Done({required this.created, required this.next});

  final _Created created;
  final String next;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return AuthShell(
      title: 'Tu cuenta está lista',
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(LucideIcons.circleCheck, size: 48, color: t.success),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Hola, '),
                  TextSpan(
                    text: created.nombres,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        '. Creamos tu cuenta'
                        '${created.signedIn ? ' y ya iniciaste sesión' : ''}.',
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(fontSize: 16),
            ),
            if (created.linked) ...[
              const SizedBox(height: 8),
              Text(
                'Agregamos tu viaje reciente a tu cuenta.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: t.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Te enviamos un mensaje para verificar tu correo. No necesitas '
              'verificarlo para comprar.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            const SizedBox(height: 24),
            if (created.signedIn) ...[
              RamButton(
                label: created.linked
                    ? 'Ver mis viajes'
                    : next == '/'
                    ? 'Buscar vuelos'
                    : 'Continuar',
                expand: true,
                onPressed: () => context.go(next),
              ),
              const SizedBox(height: 12),
              Center(
                child: InlineLink(
                  label: 'Ver mi cuenta',
                  onTap: () => context.go('/mi-cuenta'),
                ),
              ),
            ] else
              RamButton(
                label: 'Iniciar sesión',
                expand: true,
                onPressed: () =>
                    context.go('/login?next=${Uri.encodeComponent(next)}'),
              ),
          ],
        ),
      ),
    );
  }
}
