import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';

/// Configuración de la app (`--dart-define`). Las pruebas la sustituyen.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
