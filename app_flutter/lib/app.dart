import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';
import 'package:ram_alliance_app/core/router/back_navigation.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/theme_mode_controller.dart';

/// Raíz de la app: tema RAM claro/oscuro, español de Ecuador y router.
class RamApp extends ConsumerWidget {
  const RamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'RAM Alliance',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // El atrás de Android recorre el historial (en la web lo hace el navegador).
      builder: kIsWeb
          ? null
          : (context, child) =>
                BackNavigationScope(child: child ?? const SizedBox.shrink()),
      locale: const Locale('es', 'EC'),
      supportedLocales: const [Locale('es', 'EC'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
