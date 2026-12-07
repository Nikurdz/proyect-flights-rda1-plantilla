import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart' show numStyle;
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/system_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/domain/users_logic.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

const _debounce = Duration(milliseconds: 350);

/// Usuarios del panel (`AdminUsersPage.tsx`): quién puede entrar y con qué rol.
class AdminUsersPage extends ConsumerStatefulWidget {
  const AdminUsersPage({super.key});

  @override
  ConsumerState<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends ConsumerState<AdminUsersPage> {
  final _search = TextEditingController();
  Timer? _timer;
  var _q = '';
  var _rol = '';
  var _pagina = 1;
  UsuariosPagina? _last;

  @override
  void initState() {
    super.initState();
    _search.addListener(_schedule);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Espera a que se deje de escribir antes de buscar; una búsqueda nueva
  /// vuelve a la primera página.
  void _schedule() {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      final q = _search.text.trim();
      if (!mounted || q == _q) return;
      setState(() {
        _q = q;
        _pagina = 1;
      });
    });
  }

  Future<void> _changeRole(AdminUsuario u) async {
    final removing = u.esAdministrador;
    final label = removing ? 'Quitar administrador' : 'Hacer administrador';
    final done = await showAdminConfirm(
      context,
      title: label,
      confirmLabel: label,
      destructive: removing,
      errorContext: AdminContext.roles,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: removing
                      ? 'Vas a quitar el rol de administrador a '
                      : 'Vas a dar el rol de administrador a ',
                ),
                TextSpan(
                  text: u.correo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'El cambio se aplica cuando esa persona inicie sesión de nuevo.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      onConfirm: () async {
        await ref
            .read(systemRepositoryProvider)
            .cambiarRoles(
              u.clienteId,
              removing ? ['CUSTOMER'] : ['CUSTOMER', 'ADMIN'],
            );
      },
    );
    if (!done || !mounted) return;
    ref.invalidate(adminUsuariosProvider);
    showAdminToast(
      context,
      removing
          ? '${u.correo} ya no es administrador. El cambio se aplica cuando '
                'vuelva a iniciar sesión.'
          : '${u.correo} ahora es administrador. El cambio se aplica cuando '
                'vuelva a iniciar sesión.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(
      adminUsuariosProvider((q: _q, rol: _rol, pagina: _pagina)),
    );
    _last = query.value ?? _last;
    final data = _last;
    final users = data?.items ?? const <AdminUsuario>[];
    final myId = ref.watch(sessionProvider.select((s) => s.session?.ownerId));
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    final pages = data == null || data.total <= 0
        ? 1
        : (data.total / data.limite).ceil();

    final searchField = RamSuggestField(
      fieldKey: const ValueKey('users-q'),
      label: 'Buscar',
      hint: 'Correo, nombres o apellidos',
      controller: _search,
      suggestions: [
        for (final u in users) Suggestion(u.correo, hint: u.nombreCompleto),
      ],
    );
    final roleField = RamDropdown<String>(
      label: 'Rol',
      value: _rol,
      items: const {
        '': 'Todos',
        'ADMIN': 'Administrador',
        'CUSTOMER': 'Cliente',
      },
      onChanged: (v) => setState(() {
        _rol = v;
        _pagina = 1;
      }),
    );
    Widget create({required bool expand}) => RamButton(
      label: 'Crear usuario',
      icon: LucideIcons.userPlus,
      variant: RamButtonVariant.accent,
      expand: expand,
      onPressed: () => showAdminDialog<void>(
        context,
        (_) => _CreateUserDialog(
          onCreated: (correo) {
            ref.invalidate(adminUsuariosProvider);
            showAdminToast(context, 'Usuario $correo creado.');
          },
        ),
      ),
    );

    return AdminPage(
      route: '/admin/usuarios',
      description: 'Quién puede entrar al panel y con qué rol.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminNote(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text:
                        'Los cambios de rol se aplican cuando '
                        'la persona ',
                  ),
                  TextSpan(
                    text: 'inicia sesión de nuevo',
                    style: TextStyle(fontWeight: FontWeight.w700, color: t.ink),
                  ),
                  const TextSpan(
                    text:
                        ': su sesión actual conserva los roles que tenía '
                        'hasta que expire.',
                  ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, c) => c.maxWidth < 640
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          searchField,
                          const SizedBox(height: 16),
                          roleField,
                          const SizedBox(height: 16),
                          create(expand: true),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(flex: 3, child: searchField),
                          const SizedBox(width: 16),
                          Expanded(child: roleField),
                          const SizedBox(width: 16),
                          create(expand: false),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (query.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: query.error!,
                onRetry: () => ref.invalidate(adminUsuariosProvider),
              ),
            ),
          if (data == null && !query.hasError)
            const ListSkeleton(label: 'Cargando usuarios')
          else if (data != null && users.isEmpty)
            const EmptyState(
              icon: LucideIcons.users,
              title: 'No hay usuarios con estos filtros',
              description: 'Cambia la búsqueda o el rol.',
            )
          else if (data != null)
            AdminList<AdminUsuario>(
              label: 'Usuarios registrados',
              minTableWidth: 820,
              columns: const [
                AdminColumn('Usuario', flex: 2),
                AdminColumn('Rol'),
                AdminColumn('Estado', flex: 1.6),
                AdminColumn('Creado (hora de Ecuador)', flex: 1.4),
                AdminColumn('Acciones', flex: 1.6, end: true),
              ],
              items: users,
              cells: (context, u) => [
                _UserName(user: u, isSelf: u.clienteId == myId),
                _RoleBadge(user: u),
                _UserState(user: u),
                Text(
                  formatAdminDateTime(u.creadoEn),
                  style: numStyle(text.bodySmall!),
                ),
                _RoleAction(
                  user: u,
                  isSelf: u.clienteId == myId,
                  onPressed: () => _changeRole(u),
                ),
              ],
              card: (context, u) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _UserName(user: u, isSelf: u.clienteId == myId),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _RoleBadge(user: u),
                      Text(
                        formatAdminDateTime(u.creadoEn),
                        style: numStyle(text.bodySmall!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _UserState(user: u),
                  const SizedBox(height: 10),
                  _RoleAction(
                    user: u,
                    isSelf: u.clienteId == myId,
                    onPressed: () => _changeRole(u),
                    expand: true,
                  ),
                ],
              ),
            ),
          PaginationBar(
            label: 'Paginación de usuarios',
            summary:
                '${data?.total ?? 0} usuario(s) · página '
                '${data?.pagina ?? _pagina} de $pages',
            canPrevious: _pagina > 1,
            canNext: _pagina < pages,
            onPrevious: () => setState(() => _pagina = _pagina - 1),
            onNext: () => setState(() => _pagina = _pagina + 1),
          ),
        ],
      ),
    );
  }
}

class _UserName extends StatelessWidget {
  const _UserName({required this.user, required this.isSelf});

  final AdminUsuario user;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: user.nombreCompleto, style: text.labelLarge),
              if (isSelf) TextSpan(text: '  (tú)', style: text.bodySmall),
            ],
          ),
        ),
        Text(user.correo, style: text.bodySmall),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.user});

  final AdminUsuario user;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final admin = user.esAdministrador;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: admin ? t.ink : t.line,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          admin ? 'Administrador' : 'Cliente',
          style: ramStyle(12, 16, admin ? t.onInk : t.ink, weight: 600),
        ),
      ),
    );
  }
}

class _UserState extends StatelessWidget {
  const _UserState({required this.user});

  final AdminUsuario user;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (user.bloqueada) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatusBadge(label: 'Bloqueada', tone: BadgeTone.danger),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 256),
            child: Text(
              'Se desbloquea sola cuando termina el tiempo de bloqueo; no '
              'hace falta ninguna acción.',
              style: text.bodySmall,
            ),
          ),
        ],
      );
    }
    return Text(
      user.correoVerificado ? 'Correo verificado' : 'Correo sin verificar',
      style: text.bodySmall,
    );
  }
}

/// «Hacer / Quitar administrador»; un administrador no puede quitarse a sí
/// mismo el rol y la pantalla lo explica.
class _RoleAction extends StatelessWidget {
  const _RoleAction({
    required this.user,
    required this.isSelf,
    required this.onPressed,
    this.expand = false,
  });

  final AdminUsuario user;
  final bool isSelf;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final admin = user.esAdministrador;
    final blocked = !puedeQuitarseElRol(esAdmin: admin, esUnoMismo: isSelf);
    return Column(
      crossAxisAlignment: expand
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.end,
      children: [
        RamButton(
          label: admin ? 'Quitar administrador' : 'Hacer administrador',
          icon: LucideIcons.shieldCheck,
          variant: RamButtonVariant.secondary,
          expand: expand,
          onPressed: blocked ? null : onPressed,
        ),
        if (blocked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'No puedes quitarte tu propio rol de administrador.',
              textAlign: expand ? TextAlign.start : TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// El formulario de alta: la cuenta nace con el correo verificado.
class _CreateUserDialog extends ConsumerStatefulWidget {
  const _CreateUserDialog({required this.onCreated});

  final ValueChanged<String> onCreated;

  @override
  ConsumerState<_CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends ConsumerState<_CreateUserDialog> {
  final _nombres = TextEditingController();
  final _apellidos = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _telefono = TextEditingController();
  var _nacimiento = '';
  var _esAdmin = false;
  var _submitted = false;
  var _loading = false;
  Object? _error;

  List<TextEditingController> get _all => [
    _nombres,
    _apellidos,
    _correo,
    _contrasena,
    _telefono,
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

  NewUserDraft get _draft => NewUserDraft(
    nombres: _nombres.text,
    apellidos: _apellidos.text,
    correo: _correo.text,
    contrasena: _contrasena.text,
    fechaNacimiento: _nacimiento,
    telefono: _telefono.text,
    esAdmin: _esAdmin,
  );

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (validateNewUser(_draft, today: todayEcuador()).isNotEmpty) return;
    setState(() => _loading = true);
    try {
      final user = await ref
          .read(systemRepositoryProvider)
          .crearUsuario(_draft);
      if (!mounted) return;
      widget.onCreated(user.correo);
      Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted
        ? validateNewUser(_draft, today: todayEcuador())
        : <String, String>{};
    return AdminDialogFrame(
      title: 'Crear usuario',
      description: 'La cuenta nace con el correo verificado.',
      maxWidth: 640,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
        ),
        RamButton(
          label: 'Crear usuario',
          loading: _loading,
          onPressed: _submit,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            ProblemAlert(
              error: _error!,
              message: adminErrorMessage(_error, AdminContext.crearUsuario),
            ),
            const SizedBox(height: 16),
          ],
          FormRow(
            breakpoint: 520,
            children: [
              RamTextField(
                fieldKey: const ValueKey('user-nombres'),
                label: 'Nombres',
                controller: _nombres,
                errorText: errors['nombres'],
              ),
              RamTextField(
                fieldKey: const ValueKey('user-apellidos'),
                label: 'Apellidos',
                controller: _apellidos,
                errorText: errors['apellidos'],
              ),
            ],
          ),
          const SizedBox(height: 16),
          RamTextField(
            fieldKey: const ValueKey('user-correo'),
            label: 'Correo electrónico',
            keyboardType: TextInputType.emailAddress,
            controller: _correo,
            errorText: errors['correo'],
          ),
          const SizedBox(height: 16),
          RamTextField(
            fieldKey: const ValueKey('user-contrasena'),
            label: 'Contraseña inicial',
            helper: 'Al menos 10 caracteres, con una letra y un número.',
            obscureText: true,
            controller: _contrasena,
            errorText: errors['contrasena'],
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            children: [
              RamDateField(
                fieldKey: const ValueKey('user-nacimiento'),
                label: 'Fecha de nacimiento',
                value: _nacimiento,
                max: addDaysToDate(todayEcuador(), -1),
                errorText: errors['fechaNacimiento'],
                onChanged: (v) => setState(() => _nacimiento = v),
              ),
              RamTextField(
                fieldKey: const ValueKey('user-telefono'),
                label: 'Teléfono (opcional)',
                hint: '+593999999999',
                keyboardType: TextInputType.phone,
                controller: _telefono,
                errorText: errors['telefono'],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LabeledCheckbox(
            key: const ValueKey('user-admin'),
            label: 'Darle también el rol Administrador',
            helper: 'Podrá ver órdenes, gestionar vuelos y otros usuarios.',
            value: _esAdmin,
            onChanged: _loading ? null : (v) => setState(() => _esAdmin = v),
          ),
        ],
      ),
    );
  }
}
