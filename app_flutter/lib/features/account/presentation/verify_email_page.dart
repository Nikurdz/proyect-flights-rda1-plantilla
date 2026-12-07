import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/account/presentation/auth_shell.dart';

enum _VerifyState { checking, ok, invalid, missing }

/// Destino del enlace del correo de verificación: `/verificar-correo?token=…`
/// (`VerifyEmailPage.tsx`). El token solo sirve una vez: se envía una sola vez.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({this.token, super.key});

  final String? token;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  late _VerifyState _state = (widget.token ?? '').isEmpty
      ? _VerifyState.missing
      : _VerifyState.checking;

  @override
  void initState() {
    super.initState();
    if (_state == _VerifyState.checking) unawaited(_verify(widget.token!));
  }

  Future<void> _verify(String token) async {
    try {
      await ref.read(accountRepositoryProvider).verificarCorreo(token);
      if (mounted) setState(() => _state = _VerifyState.ok);
    } on Object {
      if (mounted) setState(() => _state = _VerifyState.invalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final body = switch (_state) {
      _VerifyState.checking => [
        SizedBox.square(
          dimension: 40,
          child: CircularProgressIndicator(strokeWidth: 3, color: t.goldText),
        ),
        const SizedBox(height: 16),
        Text('Estamos verificando tu correo…', style: text.bodyMedium),
      ],
      _VerifyState.ok => [
        Icon(LucideIcons.circleCheck, size: 48, color: t.success),
        const SizedBox(height: 16),
        Text(
          'Tu correo quedó verificado.',
          style: text.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        RamButton(
          label: 'Buscar vuelos',
          variant: RamButtonVariant.accent,
          onPressed: () => context.go('/'),
        ),
      ],
      _VerifyState.invalid || _VerifyState.missing => [
        Icon(LucideIcons.circleX, size: 48, color: t.danger),
        const SizedBox(height: 16),
        Text(
          _state == _VerifyState.missing
              ? 'Falta el enlace de verificación.'
              : 'El enlace no es válido o ya venció.',
          style: text.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Si necesitas un enlace nuevo, mira en Ayuda cómo pedirlo.',
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        RamButton(
          label: 'Ir a Ayuda',
          variant: RamButtonVariant.secondary,
          onPressed: () => context.go('/ayuda#cuenta'),
        ),
      ],
    };
    return AuthShell(
      title: 'Verificación de correo',
      child: Semantics(liveRegion: true, child: Column(children: body)),
    );
  }
}
