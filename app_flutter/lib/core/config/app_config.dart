/// Configuración en tiempo de compilación (`--dart-define`).
///
/// Ejemplos:
/// `flutter run -d chrome --dart-define=API_URL=http://localhost:3000/api/v1`
/// Emulador Android: `--dart-define=API_URL=http://10.0.2.2:3000/api/v1`
class AppConfig {
  const AppConfig({
    required this.apiUrl,
    required this.showTestCards,
    required this.publicWebUrl,
  });

  /// Lee los valores de `--dart-define`. Un valor vacío (p. ej. una variable
  /// de CI sin definir) cuenta como «no definido» y usa el valor por defecto.
  factory AppConfig.fromEnvironment() {
    const api = String.fromEnvironment('API_URL');
    return const AppConfig(
      apiUrl: api == '' ? defaultApiUrl : api,
      showTestCards: bool.fromEnvironment('SHOW_TEST_CARDS'),
      publicWebUrl: String.fromEnvironment('PUBLIC_WEB_URL'),
    );
  }

  /// API local por defecto (`npm run start:dev`).
  static const defaultApiUrl = 'http://localhost:3000/api/v1';

  /// Base de la API REST, con prefijo `/api/v1` y sin barra final.
  final String apiUrl;

  /// Muestra las tarjetas de prueba en el pago simulado.
  final bool showTestCards;

  /// Origen público del sitio web, para construir enlaces (p. ej. /verificar).
  final String publicWebUrl;

  /// [apiUrl] sin barra final.
  String get apiBase => apiUrl.replaceAll(RegExp(r'/+$'), '');
}
