/// Contenido de las páginas legales y de ayuda como datos: una misma lista de
/// bloques se dibuja en pantalla y se convierte a PDF («Imprimir»).
library;

/// Un tramo de texto en línea: normal, **negrita**, *cursiva* o `[enlace](/ruta)`.
class LegalSpan {
  const LegalSpan(this.text, {this.bold = false, this.italic = false, this.to});

  final String text;
  final bool bold;
  final bool italic;

  /// Ruta interna a la que lleva (si es un enlace).
  final String? to;
}

final _inline = RegExp(
  r'\*\*(.+?)\*\*|\[([^\]]+)\]\(([^)]+)\)|\*(.+?)\*',
  dotAll: true,
);

/// Convierte un texto con la marca mínima (`**negrita**`, `*cursiva*`,
/// `[texto](/ruta)`) en tramos.
List<LegalSpan> parseLegalText(String source) {
  final spans = <LegalSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(source)) {
    if (m.start > last) spans.add(LegalSpan(source.substring(last, m.start)));
    if (m.group(1) != null) {
      spans.add(LegalSpan(m.group(1)!, bold: true));
    } else if (m.group(2) != null) {
      spans.add(LegalSpan(m.group(2)!, to: m.group(3)));
    } else {
      spans.add(LegalSpan(m.group(4)!, italic: true));
    }
    last = m.end;
  }
  if (last < source.length) spans.add(LegalSpan(source.substring(last)));
  return spans;
}

/// El texto sin marcas (para el PDF).
String plainLegalText(String source) =>
    parseLegalText(source).map((s) => s.text).join();

sealed class LegalBlock {
  const LegalBlock();
}

class LegalH2 extends LegalBlock {
  const LegalH2(this.text, {this.id});

  final String text;

  /// Ancla (`/pagina#id`).
  final String? id;
}

class LegalH3 extends LegalBlock {
  const LegalH3(this.text);

  final String text;
}

class LegalP extends LegalBlock {
  const LegalP(this.text);

  final String text;
}

class LegalUl extends LegalBlock {
  const LegalUl(this.items);

  final List<String> items;
}

class LegalTable extends LegalBlock {
  const LegalTable({
    required this.headers,
    required this.rows,
    this.flex = const [],
  });

  final List<String> headers;
  final List<List<String>> rows;

  /// Peso de cada columna (por defecto, iguales).
  final List<int> flex;
}

/// Aviso de proyecto académico que lleva toda página legal.
class LegalNotice extends LegalBlock {
  const LegalNotice();
}

/// Pregunta frecuente desplegable.
class LegalFaq extends LegalBlock {
  const LegalFaq(this.question, this.answer);

  final String question;
  final String answer;
}

/// Atajos a los temas de la ayuda (no va al PDF).
class LegalTopicNav extends LegalBlock {
  const LegalTopicNav(this.topics);

  /// (ancla, título).
  final List<(String, String)> topics;
}

/// Texto del aviso de proyecto académico.
const prototypeNoticeLead = 'Proyecto académico.';
const prototypeNoticeBody =
    ' RAM Alliance es un prototipo desarrollado para un curso de integración '
    'de sistemas. Los pagos son simulados, no se emiten boletos reales y '
    'ningún cobro se realiza. Los textos de esta página describen cómo '
    'funciona el sistema y no constituyen asesoría legal.';

/// Versión de los textos legales: coincide con la que la API registra cuando
/// un cliente los acepta.
const legalVersion = '2026-10';
const legalUpdated = '5 de octubre de 2026';

/// Una página legal completa.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.path,
    required this.blocks,
    this.intro,
  });

  final String title;
  final String path;
  final String? intro;
  final List<LegalBlock> blocks;
}
