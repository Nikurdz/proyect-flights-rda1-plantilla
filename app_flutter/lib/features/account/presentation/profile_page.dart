import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/cliente.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_check_row.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/account/presentation/auth_shell.dart';

/// Mi cuenta (`ProfilePage.tsx`): nombre, correo con su estado de verificación
/// y la preferencia de ofertas por correo.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  var _saving = false;
  Object? _saveError;

  Future<void> _toggle({required bool value}) async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref.read(perfilProvider.notifier).setMarketing(value: value);
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Activaste las ofertas por correo'
                : 'Dejaste de recibir ofertas por correo',
          ),
        ),
      );
    } on Object catch (error) {
      if (mounted) setState(() => _saveError = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(perfilProvider);
    return AuthShell(
      title: 'Mi cuenta',
      subtitle: 'Tus datos y tus preferencias de comunicación.',
      wide: true,
      child: perfil.when(
        loading: () => const LoadingBlock(
          label: 'Cargando',
          child: Skeleton(height: 160, radius: 12),
        ),
        error: (error, _) => ProblemAlert(
          error: error,
          onRetry: () => ref.invalidate(perfilProvider),
        ),
        data: (cliente) => cliente == null
            ? const SizedBox.shrink()
            : _Body(
                cliente: cliente,
                saving: _saving,
                saveError: _saveError,
                onToggle: (v) => _toggle(value: v),
              ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.cliente,
    required this.saving,
    required this.saveError,
    required this.onToggle,
  });

  final ClienteView cliente;
  final bool saving;
  final Object? saveError;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 640;

    Widget fact(String label, Widget value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        const SizedBox(height: 4),
        value,
      ],
    );

    final name = fact(
      'Nombre',
      Text(
        '${cliente.nombres} ${cliente.apellidos}',
        style: text.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final mail = fact(
      'Correo',
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SelectableText(
            cliente.correo,
            style: text.bodyLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (cliente.correoVerificado)
            const RamBadge(
              label: 'Verificado',
              variant: RamBadgeVariant.success,
              icon: LucideIcons.badgeCheck,
            )
          else
            const RamBadge(
              label: 'Sin verificar',
              variant: RamBadgeVariant.warning,
              icon: LucideIcons.mailWarning,
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: name),
              const SizedBox(width: 16),
              Expanded(child: mail),
            ],
          )
        else ...[
          name,
          const SizedBox(height: 16),
          mail,
        ],
        if (!cliente.correoVerificado) ...[
          const SizedBox(height: 24),
          Semantics(
            container: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.warningSoft,
                borderRadius: BorderRadius.circular(RamRadius.xl),
                border: Border.all(color: t.warning.withValues(alpha: 0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verifica tu correo para proteger tu cuenta.',
                      style: text.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Abre el mensaje que te enviamos y entra al enlace '
                          'que trae. Verificarlo no es necesario para '
                          'comprar. Si no encuentras el mensaje, mira ',
                          style: text.bodySmall?.copyWith(color: t.ink),
                        ),
                        InlineLink(
                          label: 'cómo pedir un enlace nuevo en Ayuda',
                          onTap: () => context.go('/ayuda#cuenta'),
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
        const SizedBox(height: 24),
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.paper,
            borderRadius: BorderRadius.circular(RamRadius.xl),
            border: Border.all(color: t.line),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comunicaciones', style: text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Los mensajes del servicio, como la confirmación de tu '
                  'compra y los avisos de seguridad, siempre se envían.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 8),
                RamCheckRow(
                  value: cliente.consentimientoMarketing,
                  onChanged: saving ? null : onToggle,
                  label: const Text('Recibir ofertas y novedades por correo'),
                ),
                if (saveError != null) ...[
                  const SizedBox(height: 12),
                  ProblemAlert(error: saveError!),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Para corregir tus datos personales o eliminar tu cuenta, '
              'escríbenos desde ',
              style: text.bodySmall,
            ),
            InlineLink(
              label: 'Ayuda',
              onTap: () => context.go('/ayuda#contacto'),
            ),
            Text(
              '. Consulta cómo cuidamos tu información en la ',
              style: text.bodySmall,
            ),
            InlineLink(
              label: 'Política de privacidad',
              onTap: () => context.go('/privacidad'),
            ),
            Text('.', style: text.bodySmall),
          ],
        ),
      ],
    );
  }
}
