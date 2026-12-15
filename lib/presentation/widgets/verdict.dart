import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../../domain/scoring/site_verdict.dart';

/// The verdict for [s] under the user's search, so rent concerns quote
/// their actual budget and space.
SiteVerdict verdictFor(ScoredLocation s, SearchCriteria? criteria) =>
    SiteVerdict.of(
      s,
      context: criteria == null
          ? null
          : ScoringContext(
              requiredSqFt: criteria.requiredSqFt,
              monthlyBudget: criteria.monthlyBudget,
            ),
    );

/// Grade colors double as verdict colors, so "Strong pick" reads the
/// same green as an A.
Color verdictColor(VerdictTone tone) => switch (tone) {
  VerdictTone.strong => BizlocColors.scoreA,
  VerdictTone.good => BizlocColors.scoreB,
  VerdictTone.mixed => BizlocColors.scoreC,
  VerdictTone.risky => BizlocColors.scoreD,
  VerdictTone.blocked => BizlocColors.scoreF,
};

/// "Strong pick. Busy streets and few direct rivals; ..." with the
/// headline in the verdict color.
class VerdictText extends StatelessWidget {
  const VerdictText({
    super.key,
    required this.verdict,
    this.style,
    this.maxLines,
  });

  final SiteVerdict verdict;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
      color: scheme.onSurface,
    );
    final tone = verdictColor(verdict.tone);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${verdict.headline}. ',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              // The grade colors are tuned for light surfaces; lift them on
              // dark ones so the headline keeps its contrast.
              color: dark ? Color.lerp(tone, Colors.white, 0.35) : tone,
            ),
          ),
          TextSpan(text: verdict.summary),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: base,
    );
  }
}
