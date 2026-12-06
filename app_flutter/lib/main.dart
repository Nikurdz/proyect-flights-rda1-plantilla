import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/warm_up.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/auth/token_store_factory.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/router/url_strategy.dart';
import 'package:ram_alliance_app/core/theme/theme_mode_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // URLs sin «#» en web: /verificar/:codigo y /checkout/:offerId siguen igual
  // que en React, así los QR ya emitidos no se rompen. Conserva el ancla.
  configureUrlStrategy();
  // Sin esperar: la API escala a cero y la sonda la despierta mientras arranca la UI.
  warmUpApi(AppConfig.fromEnvironment().apiBase);

  await initTime();
  final tokenStore = createTokenStore();
  final token = await tokenStore.read();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // Un fallo de la API se muestra enseguida con «Reintentar» (como
      // `retry: false` de React Query), no tras diez reintentos automáticos.
      retry: (_, _) => null,
      overrides: [
        tokenStoreProvider.overrideWithValue(tokenStore),
        initialTokenProvider.overrideWithValue(token),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const RamApp(),
    ),
  );
}
