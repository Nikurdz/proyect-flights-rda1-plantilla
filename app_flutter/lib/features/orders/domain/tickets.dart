/// El enlace que abre el QR de un pasajero: la página pública que verifica el
/// código firmado de ese billete.
///
/// [base] es el origen público del sitio (`PUBLIC_WEB_URL`, o el origen del
/// navegador en web). Sin base no hay un sitio al que apuntar: el QR lleva el
/// código firmado tal cual, que se puede pegar en `/verificar/<código>`.
String ticketVerificationUrl(String code, {String base = ''}) {
  final origin = base.replaceAll(RegExp(r'/+$'), '');
  if (origin.isEmpty) return code;
  return '$origin/verificar/${Uri.encodeComponent(code)}';
}
