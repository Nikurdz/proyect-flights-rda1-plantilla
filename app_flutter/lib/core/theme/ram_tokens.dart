import 'package:material_ui/material_ui.dart';

/// Tokens de diseño RAM Alliance, portados de `frontend/src/styles/index.css`
/// (claro y oscuro) y `frontend/tailwind.config.js` (escala 1.25, sombras).
///
/// Se leen con `context.ram`.
@immutable
class RamTokens extends ThemeExtension<RamTokens> {
  const RamTokens({
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.gold,
    required this.goldText,
    required this.goldSoft,
    required this.onGold,
    required this.paper,
    required this.surface,
    required this.line,
    required this.lineStrong,
    required this.chrome,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.onDanger,
    required this.warning,
    required this.warningSoft,
  });

  /// Texto principal y botón primario.
  final Color ink;

  /// Texto sobre un fondo `ink`.
  final Color onInk;

  /// Texto secundario.
  final Color muted;

  /// Acento (relleno): botón de compra, destacados. No es para texto.
  final Color gold;

  /// Dorado usado como texto, icono o foco sobre paper/surface.
  final Color goldText;
  final Color goldSoft;
  final Color onGold;

  /// Fondo de página.
  final Color paper;

  /// Tarjetas y paneles.
  final Color surface;

  /// Divisores y bordes decorativos.
  final Color line;

  /// Borde de controles (contraste >= 3:1).
  final Color lineStrong;

  /// Superficie de marca siempre oscura (hero, asiento ocupado).
  final Color chrome;

  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color onDanger;
  final Color warning;
  final Color warningSoft;

  static const light = RamTokens(
    ink: Color(0xFF0B0E14),
    onInk: Color(0xFFFFFFFF),
    muted: Color(0xFF4F5868),
    gold: Color(0xFFAB9159),
    goldText: Color(0xFF7A6532),
    goldSoft: Color(0xFFF4EFE4),
    onGold: Color(0xFF0B0E14),
    paper: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFE3E5EA),
    lineStrong: Color(0xFF808896),
    chrome: Color(0xFF0B0E14),
    success: Color(0xFF1F7A4D),
    successSoft: Color(0xFFE8F5EE),
    danger: Color(0xFFB42318),
    dangerSoft: Color(0xFFFDECEA),
    onDanger: Color(0xFFFFFFFF),
    warning: Color(0xFFA15C07),
    warningSoft: Color(0xFFFDF1DC),
  );

  static const dark = RamTokens(
    ink: Color(0xFFECEEF2),
    onInk: Color(0xFF0B0E14),
    muted: Color(0xFF9AA3B2),
    gold: Color(0xFFC9AE72),
    goldText: Color(0xFFD8C08A),
    goldSoft: Color(0xFF2A2418),
    onGold: Color(0xFF0B0E14),
    paper: Color(0xFF0B0E14),
    surface: Color(0xFF151A23),
    line: Color(0xFF262C38),
    lineStrong: Color(0xFF626C7E),
    chrome: Color(0xFF1B2230),
    success: Color(0xFF4CC38A),
    successSoft: Color(0xFF12281D),
    danger: Color(0xFFF2766B),
    dangerSoft: Color(0xFF33161A),
    onDanger: Color(0xFF0B0E14),
    warning: Color(0xFFE8A33D),
    warningSoft: Color(0xFF33260F),
  );

  /// Sombras (`tailwind.config.js`): xs, card, card-hover y elevated.
  List<BoxShadow> get shadowCard => const [
    BoxShadow(color: Color(0x0D0B0E14), blurRadius: 2, offset: Offset(0, 1)),
  ];

  List<BoxShadow> get shadowCardHover => const [
    BoxShadow(
      color: Color(0x1A0B0E14),
      blurRadius: 12,
      spreadRadius: -2,
      offset: Offset(0, 4),
    ),
  ];

  List<BoxShadow> get shadowElevated => const [
    BoxShadow(
      color: Color(0x470B0E14),
      blurRadius: 36,
      spreadRadius: -8,
      offset: Offset(0, 16),
    ),
    BoxShadow(color: Color(0x1A0B0E14), blurRadius: 6, offset: Offset(0, 2)),
  ];

  @override
  RamTokens copyWith() => this;

  @override
  RamTokens lerp(ThemeExtension<RamTokens>? other, double t) {
    if (other is! RamTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RamTokens(
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      muted: mix(muted, other.muted),
      gold: mix(gold, other.gold),
      goldText: mix(goldText, other.goldText),
      goldSoft: mix(goldSoft, other.goldSoft),
      onGold: mix(onGold, other.onGold),
      paper: mix(paper, other.paper),
      surface: mix(surface, other.surface),
      line: mix(line, other.line),
      lineStrong: mix(lineStrong, other.lineStrong),
      chrome: mix(chrome, other.chrome),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      onDanger: mix(onDanger, other.onDanger),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
    );
  }
}

/// Escala tipográfica 1.25: 14 / 16 / 20 / 25 / 31 / 39 / 49.
abstract final class RamType {
  static const small = 14.0;
  static const body = 16.0;
  static const lead = 20.0;
  static const title = 25.0;
  static const heading = 31.0;
  static const display = 39.0;
  static const hero = 49.0;
}

/// Radios de borde (rounded-lg = 8, rounded-xl = 12).
abstract final class RamRadius {
  static const lg = 8.0;
  static const xl = 12.0;
}

extension RamThemeContext on BuildContext {
  /// Tokens RAM del tema actual.
  RamTokens get ram => Theme.of(this).extension<RamTokens>()!;
}
