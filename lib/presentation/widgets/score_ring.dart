import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/scored_location.dart';

/// Circular 0-100 score with the letter grade in the middle.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    this.size = 64,
    this.strokeWidth,
    this.showGrade = true,
    this.animate = false,
  });

  final double score;
  final double size;
  final double? strokeWidth;
  final bool showGrade;

  /// Sweep the ring in from zero. Used once, on the detail screen; lists
  /// draw it static so scrolling stays cheap.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final grade = Grade.forScore(score);
    final color = BizlocColors.forScore(score);
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    final stroke = strokeWidth ?? size * 0.055;
    return Semantics(
      label:
          'Location score ${score.round()} out of 100, '
          'grade ${grade.letter}',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: animate ? 0 : score, end: score),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            fraction: value / 100,
            color: color,
            track: track,
            stroke: stroke,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.round()}',
                    style: TextStyle(
                      fontSize: size * 0.3,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                  if (showGrade && size >= 48)
                    Text(
                      grade.letter,
                      style: TextStyle(
                        fontSize: math.max(10, size * 0.16),
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double fraction;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0, 1),
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

/// Compact pill showing score and grade, e.g. "82 A".
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score, this.dense = false});

  final double score;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final grade = Grade.forScore(score);
    return Semantics(
      label: 'Score ${score.round()}, grade ${grade.letter}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 6 : 8,
          vertical: dense ? 2 : 4,
        ),
        decoration: BoxDecoration(
          color: BizlocColors.forScore(score),
          borderRadius: BorderRadius.circular(BizlocRadius.chip),
        ),
        child: Text(
          '${score.round()} ${grade.letter}',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: dense ? 12 : 14,
          ),
        ),
      ),
    );
  }
}
