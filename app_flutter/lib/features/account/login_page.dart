import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/router/guards.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';

/// Inicio de sesión (versión mínima de F0: correo y contraseña).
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
  ProblemDetails? _problem;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _problem = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .login(_email.text.trim(), _password.text);
      if (mounted) context.go(safeNext(widget.next));
    } on ProblemDetails catch (e) {
      if (mounted) setState(() => _problem = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return ContentWidth(
      maxWidth: 480,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: RamCard(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Iniciar sesión', style: text.headlineMedium),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Entra para ver tus viajes y tu cuenta.',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  RamTextField(
                    label: 'Correo electrónico',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return 'Ingresa el correo.';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                        return 'Ingresa un correo válido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  RamTextField(
                    label: 'Contraseña',
                    controller: _password,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _submit(),
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa la contraseña.'
                        : null,
                  ),
                  if (_problem != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.dangerSoft,
                          borderRadius: BorderRadius.circular(RamRadius.lg),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _problem!.message,
                            style: text.bodySmall?.copyWith(color: t.danger),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  RamButton(
                    label: 'Iniciar sesión',
                    loading: _loading,
                    expand: true,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                  RamButton(
                    label: 'Crear una cuenta',
                    variant: RamButtonVariant.ghost,
                    expand: true,
                    onPressed: () => context.go('/registro'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
