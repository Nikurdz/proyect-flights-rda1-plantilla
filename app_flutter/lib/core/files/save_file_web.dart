import 'dart:js_interop';

import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:web/web.dart' as web;

/// Web: descarga con un enlace temporal (`Blob` + `download`).
FileSaver createFileSaver() => const _WebFileSaver();

class _WebFileSaver implements FileSaver {
  const _WebFileSaver();

  @override
  Future<SavedFile> saveText({
    required String filename,
    required String content,
    String mimeType = 'text/csv',
  }) async {
    final text = content.startsWith(utf8Bom) ? content : '$utf8Bom$content';
    final blob = web.Blob(
      [text.toJS].toJS,
      web.BlobPropertyBag(type: '$mimeType;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = filename
      ..style.display = 'none';
    web.document.body?.append(link);
    link
      ..click()
      ..remove();
    web.URL.revokeObjectURL(url);
    return SavedFile(name: filename);
  }
}
