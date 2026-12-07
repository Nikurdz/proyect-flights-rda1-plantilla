import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:share_plus/share_plus.dart';

/// Android/Windows: escribe el archivo y, en Android, abre la hoja de compartir
/// (guardar en Drive, enviar por correo…); en Windows lo deja en Descargas.
FileSaver createFileSaver() => const _IoFileSaver();

class _IoFileSaver implements FileSaver {
  const _IoFileSaver();

  @override
  Future<SavedFile> saveText({
    required String filename,
    required String content,
    String mimeType = 'text/csv',
  }) async {
    final text = content.startsWith(utf8Bom) ? content : '$utf8Bom$content';
    final bytes = utf8.encode(text);
    final share = defaultTargetPlatform == TargetPlatform.android;
    final dir = share
        ? await getTemporaryDirectory()
        : (await getDownloadsDirectory()) ??
              await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes, flush: true);
    if (share) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mimeType, name: filename)],
          subject: filename,
        ),
      );
    }
    return SavedFile(name: filename, location: file.path, shared: share);
  }
}
