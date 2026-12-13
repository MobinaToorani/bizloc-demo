import 'package:material_ui/material_ui.dart';

/// Brand palette used across the app.
abstract final class BizlocColors {
  static const navy = Color(0xFF0E2A47);
  static const teal = Color(0xFF13A89E);
  static const amber = Color(0xFFF5A623);

  /// Third series color for compare charts; readable on light and dark.
  static const steel = Color(0xFF4F7DB0);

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

/// Corner radii. Small things get small corners; only sheets get 12.
abstract final class BizlocRadius {
  static const chip = 4.0;
  static const control = 6.0;
  static const card = 8.0;
  static const sheet = 12.0;
}

/// Light and dark themes built on the Bizloc brand colors.
///
/// Type is Overpass, an open font drawn from the US Highway Gothic road
/// signs: a wayfinding face for an app about where to put a business.
abstract final class BizlocTheme {
  static const _fontFamily = 'Overpass';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: BizlocColors.navy).copyWith(
      primary: BizlocColors.navy,
      onPrimary: Colors.white,
      secondary: BizlocColors.tealOnLight,
      onSecondary: Colors.white,
      tertiary: BizlocColors.amber,
      onTertiary: BizlocColors.navy,
      surface: Colors.white,
      onSurface: const Color(0xFF15202B),
      onSurfaceVariant: const Color(0xFF4A5763),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF5F7F8),
      surfaceContainer: const Color(0xFFEFF2F4),
      surfaceContainerHigh: const Color(0xFFE8ECEF),
      surfaceContainerHighest: const Color(0xFFE1E6EA),
      outline: const Color(0xFF7D8A96),
      outlineVariant: const Color(0xFFD5DCE1),
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BizlocColors.navy,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF8FD8CF),
          onPrimary: const Color(0xFF00201D),
          secondary: const Color(0xFF5FD4C9),
          onSecondary: const Color(0xFF00201D),
          tertiary: BizlocColors.amber,
          onTertiary: BizlocColors.navy,
          surface: BizlocColors.darkSurface,
          onSurface: const Color(0xFFE6EDF3),
          onSurfaceVariant: const Color(0xFFA9B6C2),
          surfaceContainerLowest: const Color(0xFF071422),
          surfaceContainerLow: const Color(0xFF0F2236),
          surfaceContainer: const Color(0xFF13283E),
          surfaceContainerHigh: const Color(0xFF182F47),
          surfaceContainerHighest: const Color(0xFF1E3651),
          outline: const Color(0xFF6F8296),
          outlineVariant: const Color(0xFF2A4058),
        );
    return _base(scheme);
  }

  static TextTheme _textTheme(TextTheme t) {
    const tabular = [FontFeature.tabularFigures()];
    TextStyle? tune(TextStyle? s, {FontWeight? weight, double? spacing}) =>
        s?.copyWith(
          fontWeight: weight,
          letterSpacing: spacing,
          fontFeatures: tabular,
        );
    return t.copyWith(
      displayLarge: tune(t.displayLarge, weight: FontWeight.w800, spacing: -1),
      displayMedium: tune(
        t.displayMedium,
        weight: FontWeight.w800,
        spacing: -0.8,
      ),
      displaySmall: tune(
        t.displaySmall,
        weight: FontWeight.w800,
        spacing: -0.6,
      ),
      headlineLarge: tune(t.headlineLarge, weight: FontWeight.w700),
      headlineMedium: tune(t.headlineMedium, weight: FontWeight.w700),
      headlineSmall: tune(t.headlineSmall, weight: FontWeight.w700),
      titleLarge: tune(t.titleLarge, weight: FontWeight.w700),
      titleMedium: tune(t.titleMedium, weight: FontWeight.w700),
      titleSmall: tune(t.titleSmall, weight: FontWeight.w600),
      bodyLarge: tune(t.bodyLarge),
      bodyMedium: tune(t.bodyMedium),
      bodySmall: tune(t.bodySmall),
      labelLarge: tune(t.labelLarge, weight: FontWeight.w600),
      labelMedium: tune(t.labelMedium, weight: FontWeight.w600),
      labelSmall: tune(t.labelSmall, weight: FontWeight.w600),
    );
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: _fontFamily,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: scheme.surface,
    );
    const controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(BizlocRadius.control)),
    );
    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.chip),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: controlShape,
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: controlShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.control),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BizlocRadius.sheet),
          ),
        ),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
