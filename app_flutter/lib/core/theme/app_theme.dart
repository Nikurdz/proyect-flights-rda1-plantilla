import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Familia declarada en `pubspec.yaml` (Instrument Sans, fuente variable).
const fontFamily = 'InstrumentSans';

/// Respaldo para los símbolos que Instrument Sans no trae (flechas `→`, `≥`,
/// `✓`…): un subconjunto de DejaVu Sans empaquetado (`pubspec.yaml`), para que
/// se dibujen sin red en Android y Windows y no salgan como «tofu».
const fontFamilyFallback = ['SymbolsFallback'];

/// Estilo de texto de la marca con el eje de peso de la fuente variable.
TextStyle ramStyle(
  double size,
  double height,
  Color color, {
  int weight = 400,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: fontFamily,
  fontFamilyFallback: fontFamilyFallback,
  fontSize: size,
  height: height / size,
  color: color,
  letterSpacing: letterSpacing,
  fontWeight: FontWeight.values[(weight ~/ 100) - 1],
  fontVariations: [FontVariation('wght', weight.toDouble())],
);

TextTheme _textTheme(RamTokens t) => TextTheme(
  displayLarge: ramStyle(
    RamType.hero,
    52,
    t.ink,
    weight: 600,
    letterSpacing: -1.2,
  ),
  displayMedium: ramStyle(
    RamType.display,
    44,
    t.ink,
    weight: 600,
    letterSpacing: -0.8,
  ),
  displaySmall: ramStyle(
    RamType.heading,
    36,
    t.ink,
    weight: 600,
    letterSpacing: -0.5,
  ),
  headlineMedium: ramStyle(
    RamType.title,
    30.4,
    t.ink,
    weight: 600,
    letterSpacing: -0.25,
  ),
  headlineSmall: ramStyle(RamType.lead, 28, t.ink, weight: 600),
  titleLarge: ramStyle(RamType.lead, 28, t.ink, weight: 600),
  titleMedium: ramStyle(RamType.body, 24, t.ink, weight: 600),
  titleSmall: ramStyle(RamType.small, 20, t.ink, weight: 600),
  bodyLarge: ramStyle(RamType.lead, 28, t.ink),
  bodyMedium: ramStyle(RamType.body, 24, t.ink),
  bodySmall: ramStyle(RamType.small, 20, t.muted),
  labelLarge: ramStyle(RamType.small, 20, t.ink, weight: 600),
  labelMedium: ramStyle(13, 18, t.muted, weight: 500),
  labelSmall: ramStyle(12, 16, t.muted, weight: 500),
);

/// Tema claro u oscuro de RAM Alliance construido desde [RamTokens].
ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? RamTokens.dark : RamTokens.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.ink,
    onPrimary: t.onInk,
    secondary: t.gold,
    onSecondary: t.onGold,
    error: t.danger,
    onError: t.onDanger,
    surface: t.surface,
    onSurface: t.ink,
    outline: t.lineStrong,
    outlineVariant: t.line,
    surfaceContainerHighest: t.paper,
  );
  final text = _textTheme(t);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(RamRadius.lg),
    borderSide: BorderSide(color: t.lineStrong),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.paper,
    canvasColor: t.surface,
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    textTheme: text,
    dividerColor: t.line,
    dividerTheme: DividerThemeData(color: t.line, space: 1, thickness: 1),
    splashFactory: NoSplash.splashFactory,
    focusColor: t.goldText.withValues(alpha: 0.16),
    hoverColor: t.ink.withValues(alpha: 0.05),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.goldText,
      selectionColor: t.gold.withValues(alpha: 0.45),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: text.bodyMedium!.copyWith(color: t.muted),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: t.goldText, width: 2),
      ),
      errorBorder: border.copyWith(borderSide: BorderSide(color: t.danger)),
      focusedErrorBorder: border.copyWith(
        borderSide: BorderSide(color: t.danger, width: 2),
      ),
      errorStyle: text.bodySmall!.copyWith(color: t.danger),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: t.surface),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.ink,
      contentTextStyle: text.bodyMedium!.copyWith(color: t.onInk),
      behavior: SnackBarBehavior.floating,
    ),
    extensions: [t],
  );
}
