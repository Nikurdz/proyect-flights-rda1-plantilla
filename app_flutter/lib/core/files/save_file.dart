import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/files/save_file_stub.dart'
    if (dart.library.js_interop) 'package:ram_alliance_app/core/files/save_file_web.dart'
    if (dart.library.io) 'package:ram_alliance_app/core/files/save_file_io.dart'
    as impl;

/// Resultado de guardar un archivo.
class SavedFile {
  const SavedFile({required this.name, this.location, this.shared = false});

  /// Nombre del archivo.
  final String name;

  /// Dónde quedó (carpeta de descargas o ruta temporal); `null` en la web, que
  /// lo entrega al navegador.
  final String? location;

  /// Se abrió la hoja de compartir del sistema (Android).
  final bool shared;
}

/// Guarda o entrega un archivo de texto a la persona: descarga en la web,
/// hoja de compartir en Android y carpeta de descargas en Windows. Reutilizable
/// por cualquier exportación (CSV, JSON…).
abstract interface class FileSaver {
  Future<SavedFile> saveText({
    required String filename,
    required String content,
    String mimeType = 'text/csv',
  });
}

/// Marca de orden de bytes UTF-8: Excel la necesita para abrir bien las tildes.
const utf8Bom = '﻿';

/// El guardador de la plataforma. Las pruebas lo sustituyen con uno falso.
final fileSaverProvider = Provider<FileSaver>((ref) => impl.createFileSaver());
