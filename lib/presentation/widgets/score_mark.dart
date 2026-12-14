import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/scored_location.dart';

/// A location score shown as a number over a 0-100 strip.
///
/// The strip marks this site in its score color and every other site in the
/// same search as a faint tick, so a 72 reads as "near the top of 59 sites"
/// rather than as a grade on its own. This replaces the ring and pill badge
/// the demo used to have.
class ScoreMark extends StatelessWidget {
  const ScoreMark({
    super.key,
    required this.score,
    this.cohort = const [],
    this.large = false,
  });

  final double score;

  /// Scores of the other sites in the same search, for context ticks.
  final List<double> cohort;

  /// The detail-screen version: a big number over a wide strip.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final grade = Grade.forScore(score);
    final scheme = Theme.of(context).colorScheme;
    final number = Text(
      '${score.round()}',
      style: TextStyle(
        fontSize: large ? 64 : 24,
        fontWeight: FontWeight.w700,
        height: 1,
        letterSpacing: large ? -1.5 : -0.4,
        color: scheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final strip = ScoreStrip(
      score: score,
      cohort: cohort,
      width: large ? 240 : 44,
      height: large ? 14 : 8,
    );
    return Semantics(
      label: large
          ? 'Location score ${score.round()} out of 100, grade ${grade.letter}'
          : 'Score ${score.round()}, grade ${grade.letter}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fixed height, so the mark lays out the same whatever the text
          // scale or font metrics.
          SizedBox(
            height: large ? 64 : 26,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: number,
            ),
          ),
          SizedBox(height: large ? 10 : 5),
          strip,
          if (large) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: 240,
              child: DefaultTextStyle.merge(
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text('0'), Text('50'), Text('100')],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A 0-100 track with a tick for every site in [cohort] and a stronger tick
/// in the score color for [score].
class ScoreStrip extends StatelessWidget {
  const ScoreStrip({
    super.key,
    required this.score,
    required this.width,
    required this.height,
    this.cohort = const [],
  });

  final double score;
  final List<double> cohort;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size(width, height),
      painter: _StripPainter(
        score: score,
        cohort: cohort,
        color: BizlocColors.forScore(score),
        track: scheme.outline,
        tick: scheme.outline.withValues(alpha: 0.45),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter({
    required this.score,
    required this.cohort,
    required this.color,
    required this.track,
    required this.tick,
  });

  final double score;
  final List<double> cohort;
  final Color color;
  final Color track;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double s) => (s.clamp(0, 100) / 100) * size.width;
    final base = size.height - 0.5;
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()
        ..color = track
        ..strokeWidth = 1,
    );
    final tickPaint = Paint()
      ..color = tick
      ..strokeWidth = 1;
    for (final s in cohort) {
      canvas.drawLine(
        Offset(x(s), base),
        Offset(x(s), size.height * 0.45),
        tickPaint,
      );
    }
    final w = size.height >= 12 ? 4.0 : 3.0;
    canvas.drawRect(
      Rect.fromLTWH(
        (x(score) - w / 2).clamp(0, size.width - w),
        0,
        w,
        size.height,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.score != score ||
      old.color != color ||
      old.track != track ||
      !identical(old.cohort, cohort);
}
