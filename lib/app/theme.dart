import 'package:material_ui/material_ui.dart';

/// Brand palette used across the app.
abstract final class BizlocColors {
  static const navy = Color(0xFF0E2A47);
  static const teal = Color(0xFF13A89E);
  static const amber = Color(0xFFF5A623);

  /// Darker teal for text and filled controls on light surfaces: brand teal
  /// is below 4.5:1 contrast there for small text.
  static const tealOnLight = Color(0xFF0B766E);

  /// Dark surfaces are tinted towards the brand navy.
  static const darkSurface = Color(0xFF0A1A2C);

  // Score scale, chosen to keep at least 3:1 contrast with white text.
  static const scoreA = Color(0xFF0B8A5E);
  static const scoreB = Color(0xFF13867E);
  static const scoreC = Color(0xFFB7791F);
  static const scoreD = Color(0xFFC2541B);
  static const scoreF = Color(0xFFB3261E);

  /// Color for a 0-100 location score (matches the A-F grade bands).
  static Color forScore(double score) {
    if (score >= 80) return scoreA;
    if (score >= 70) return scoreB;
    if (score >= 60) return scoreC;
    if (score >= 50) return scoreD;
    return scoreF;
  }
}

/// Light and dark themes built on the Bizloc brand colors.
abstract final class BizlocTheme {
  static const _fontFamily = 'Inter';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: BizlocColors.teal).copyWith(
      primary: BizlocColors.navy,
      onPrimary: Colors.white,
      secondary: BizlocColors.tealOnLight,
      onSecondary: Colors.white,
      tertiary: BizlocColors.amber,
      onTertiary: BizlocColors.navy,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BizlocColors.teal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF5FD4C9),
          onPrimary: const Color(0xFF00201D),
          secondary: BizlocColors.teal,
          onSecondary: Colors.white,
          tertiary: BizlocColors.amber,
          onTertiary: BizlocColors.navy,
          surface: BizlocColors.darkSurface,
        );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: _fontFamily,
      visualDensity: VisualDensity.standard,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
