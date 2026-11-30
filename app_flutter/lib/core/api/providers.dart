import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/data/localidades_repository.dart';
import 'package:ram_alliance_app/core/api/wake_up_monitor.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';

/// Estado del aviso "servidor despertando".
class WakeUpController extends Notifier<WakeUpStatus> {
  @override
  WakeUpStatus build() => const WakeUpStatus();

  // ignore: use_setters_to_change_properties
  void update(WakeUpStatus status) => state = status;
}

final wakeUpProvider = NotifierProvider<WakeUpController, WakeUpStatus>(
  WakeUpController.new,
);

/// Cliente HTTP único de la app. Las pruebas lo sustituyen con un adaptador
/// falso.
final apiClientProvider = Provider<ApiClient>((ref) {
  final monitor = WakeUpMonitor(
    onChange: (status) => ref.read(wakeUpProvider.notifier).update(status),
  );
  ref.onDispose(monitor.dispose);
  return ApiClient(
    config: ref.watch(appConfigProvider),
    readToken: () => ref.read(sessionProvider).token,
    onUnauthorized: () => ref.read(sessionProvider.notifier).logout(),
    wakeUp: monitor,
  );
});

final localidadesRepositoryProvider = Provider<LocalidadesRepository>(
  (ref) => LocalidadesRepository(ref.watch(apiClientProvider)),
);
