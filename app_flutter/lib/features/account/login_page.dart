import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/account/domain/registration_rules.dart';
import 'package:ram_alliance_app/features/account/presentation/auth_shell.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

final _emailShape = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Inicio de sesión (`LoginPage.tsx`). Con `?next=` vuelve a esa ruta; sin él,
/// un administrador va al panel y un cliente a «Mis viajes».
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({this.next, super.key});

  /// Ruta interna a la que volver tras iniciar sesión.
  final String? next;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _loading = false;
  var _showPassword = false;
  var _left = false;
  Object? _error;

  String? get _next => safeInternalPath(widget.next);

  @override
  void initState() {
    super.initState();
    // Quien ya inició sesión no tiene nada que hacer aquí.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _leaveIfCustomer(ref.read(sessionProvider).session);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _leaveIfCustomer(Session? session) {
    if (_left || !mounted || session == null || !session.isCustomer) return;
    _left = true;
    context.go(_next ?? (session.isAdmin ? '/admin' : '/mis-ordenes'));
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .login(_email.text.trim(), _password.text);
      // Una sesión nueva olvida la última orden vista (como en React).
      ref.read(lastOrderProvider.notifier).save(null);
      _leaveIfCustomer(ref.read(sessionProvider).session);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final next = _next;
    return AuthShell(
      title: 'Iniciar sesión',
      subtitle: 'Entra para ver tus viajes y comprar con tus datos guardados.',
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                ProblemAlert(
                  error: _error!,
                  title: 'No pudimos iniciar tu sesión',
                ),
                const SizedBox(height: 24),
              ],
              RamTextField(
                label: 'Correo electrónico',
                fieldKey: const ValueKey('login-email'),
                controller: _email,
                hint: 'nombre@ejemplo.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                prefixIcon: const Icon(LucideIcons.mail, size: 16),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Escribe tu correo electrónico.';
                  if (!_emailShape.hasMatch(v)) {
                    return 'Revisa tu correo: debe parecerse a '
                        'nombre@ejemplo.com.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              RamTextField(
                label: 'Contraseña',
                fieldKey: const ValueKey('login-password'),
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                prefixIcon: const Icon(LucideIcons.lock, size: 16),
                onSubmitted: (_) => _submit(),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Escribe tu contraseña.'
                    : null,
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: ShowPasswordToggle(
                  shown: _showPassword,
                  label: 'contraseña',
                  onTap: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
              const SizedBox(height: 8),
              RamButton(
                label: 'Iniciar sesión',
                loading: _loading,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      LinkLine(
                        lead: '¿Aún no tienes cuenta?',
                        linkLabel: 'Crear cuenta',
                        onTap: () => context.go(
                          next == null
                              ? '/registro'
                              : '/registro?next=${Uri.encodeComponent(next)}',
                        ),
                      ),
                      LinkLine(
                        lead: '¿Compraste como invitado?',
                        linkLabel: 'Consulta tu viaje con tu código de reserva',
                        onTap: () => context.go('/recuperar-orden'),
                      ),
                      LinkLine(
                        lead: '¿Necesitas ayuda?',
                        linkLabel: 'Mira las preguntas sobre tu cuenta',
                        onTap: () => context.go('/ayuda#cuenta'),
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

/// «Mostrar contraseña» / «Ocultar contraseña» (objetivo táctil de 44); lo
/// comparten el inicio de sesión y el registro.
class ShowPasswordToggle extends StatelessWidget {
  const ShowPasswordToggle({
    required this.shown,
    required this.label,
    required this.onTap,
    super.key,
  });

  final bool shown;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      button: true,
      toggled: shown,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RamRadius.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                shown ? LucideIcons.eyeOff : LucideIcons.eye,
                size: 16,
                color: t.muted,
              ),
              const SizedBox(width: 6),
              Text(
                '${shown ? 'Ocultar' : 'Mostrar'} $label',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: t.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
