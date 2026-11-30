import 'package:ram_alliance_app/core/files/save_file.dart';

/// Plataforma sin soporte: nunca se usa en las tres compilaciones reales.
FileSaver createFileSaver() => const _UnsupportedFileSaver();

class _UnsupportedFileSaver implements FileSaver {
  const _UnsupportedFileSaver();

  @override
  Future<SavedFile> saveText({
    required String filename,
    required String content,
    String mimeType = 'text/csv',
  }) => throw UnsupportedError('Guardar archivos no está disponible aquí.');
}
