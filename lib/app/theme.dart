import 'package:material_ui/material_ui.dart';

/// Brand palette. Muted, so the data carries the color and the chrome
/// stays quiet. The accent is a dulled road-sign blue, to go with the
/// Highway Gothic lineage of the typeface; neutrals are cool greys, so the
/// app does not drift into the warm off-white and sage look of generated
/// sites.
abstract final class BizlocColors {
  /// Primary accent for actions, links and selection.
  static const accent = Color(0xFF2F5A85);

  /// Ink navy, kept for the splash and the wordmark.
  static const navy = Color(0xFF22344A);

  /// Data series: "this area" in charts and the survival bars.
  static const teal = Color(0xFF6A8DB3);

  /// Data series: "target" in charts, and warnings.
  static const amber = Color(0xFFC49A5A);

  /// Third series color for compare charts.
  static const steel = Color(0xFF6E737B);

  /// Accent for text and filled controls on light surfaces.
  static const tealOnLight = accent;

  /// Page background in light mode: a cool, near-white grey.
  static const paper = Color(0xFFF8F9FA);

  /// Page background in dark mode: a neutral charcoal.
  static const darkSurface = Color(0xFF16181B);

  // Score scale. Muted, but each keeps at least 4.5:1 with white text
  // and on the light page.
  static const scoreA = Color(0xFF4C7559);
  static const scoreB = Color(0xFF477571);
  static const scoreC = Color(0xFF8C6D33);
  static const scoreD = Color(0xFFA05A3B);
  static const scoreF = Color(0xFF99463F);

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
    final scheme = ColorScheme.fromSeed(seedColor: BizlocColors.accent)
        .copyWith(
          primary: BizlocColors.accent,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFE2EAF3),
          onPrimaryContainer: const Color(0xFF15283D),
          secondary: BizlocColors.accent,
          onSecondary: Colors.white,
          tertiary: const Color(0xFF8A6A35),
          onTertiary: Colors.white,
          tertiaryContainer: const Color(0xFFF2EBDF),
          onTertiaryContainer: const Color(0xFF4A3A1C),
          surface: BizlocColors.paper,
          onSurface: const Color(0xFF23272E),
          onSurfaceVariant: const Color(0xFF5E6268),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFF2F4F6),
          surfaceContainer: const Color(0xFFECEFF2),
          surfaceContainerHigh: const Color(0xFFE6E9ED),
          surfaceContainerHighest: const Color(0xFFDFE3E8),
          outline: const Color(0xFF878D95),
          outlineVariant: const Color(0xFFDDE1E6),
          inverseSurface: const Color(0xFF2C2F34),
          onInverseSurface: const Color(0xFFEEF1F4),
        );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BizlocColors.accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFA3BEDC),
          onPrimary: const Color(0xFF10202F),
          primaryContainer: const Color(0xFF263547),
          onPrimaryContainer: const Color(0xFFD6E3F1),
          secondary: const Color(0xFFA3BEDC),
          onSecondary: const Color(0xFF10202F),
          tertiary: const Color(0xFFD2B486),
          onTertiary: const Color(0xFF2B2213),
          tertiaryContainer: const Color(0xFF3A3123),
          onTertiaryContainer: const Color(0xFFEBDDC5),
          surface: BizlocColors.darkSurface,
          onSurface: const Color(0xFFE3E6EA),
          onSurfaceVariant: const Color(0xFFA3A7AD),
          surfaceContainerLowest: const Color(0xFF111315),
          surfaceContainerLow: const Color(0xFF1B1E21),
          surfaceContainer: const Color(0xFF202327),
          surfaceContainerHigh: const Color(0xFF25292D),
          surfaceContainerHighest: const Color(0xFF2C3035),
          outline: const Color(0xFF70757C),
          outlineVariant: const Color(0xFF2F3338),
          inverseSurface: const Color(0xFFE3E6EA),
          onInverseSurface: const Color(0xFF23272E),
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
      displayLarge: tune(t.displayLarge, weight: FontWeight.w700, spacing: -1),
      displayMedium: tune(
        t.displayMedium,
        weight: FontWeight.w700,
        spacing: -0.8,
      ),
      displaySmall: tune(
        t.displaySmall,
        weight: FontWeight.w700,
        spacing: -0.6,
      ),
      headlineLarge: tune(
        t.headlineLarge,
        weight: FontWeight.w600,
        spacing: -0.4,
      ),
      headlineMedium: tune(
        t.headlineMedium,
        weight: FontWeight.w600,
        spacing: -0.3,
      ),
      headlineSmall: tune(t.headlineSmall, weight: FontWeight.w600),
      titleLarge: tune(t.titleLarge, weight: FontWeight.w600),
      titleMedium: tune(t.titleMedium, weight: FontWeight.w600),
      titleSmall: tune(t.titleSmall, weight: FontWeight.w600),
      bodyLarge: tune(t.bodyLarge)?.copyWith(height: 1.55),
      bodyMedium: tune(t.bodyMedium)?.copyWith(height: 1.5),
      bodySmall: tune(t.bodySmall),
      labelLarge: tune(t.labelLarge, weight: FontWeight.w600),
      labelMedium: tune(t.labelMedium, weight: FontWeight.w500),
      labelSmall: tune(t.labelSmall, weight: FontWeight.w500),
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
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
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
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: controlShape,
          elevation: 0,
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
          shape: controlShape,
          side: BorderSide(color: scheme.outline),
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.control),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.control),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.6)),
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
        trackHeight: 3,
        tickMarkShape: SliderTickMarkShape.noTickMark,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        // Inset the track by the thumb radius only, so a thumb at either
        // end lines up with the label above it instead of sitting 24 px in.
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(BizlocRadius.chip),
        ),
        textStyle: TextStyle(
          fontFamily: _fontFamily,
          color: scheme.onInverseSurface,
          fontSize: 12,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}

/// A short fade with a small rise: cheap to render, so it stays smooth on
/// the web and on low-end phones. Full-screen dialogs (New analysis) rise
/// from further down, like a sheet.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 240);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 200);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final rise = route.fullscreenDialog ? 0.08 : 0.025;
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: Offset(0, rise),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
