import '../entities/entities.dart';
import 'score_factor.dart';

/// How a site reads at a glance.
enum VerdictTone {
  strong('Strong pick'),
  good('Worth a look'),
  mixed('Mixed'),
  risky('Risky'),
  blocked('Not allowed here');

  const VerdictTone(this.headline);

  final String headline;
}

/// A one-line read on a site: a headline ("Strong pick") and a sentence
/// naming what carries the score and what to watch.
///
/// It is written from the factor scores, so it always agrees with the
/// numbers beside it. A trained model could replace [SiteVerdict.of]
/// without changing the screens.
class SiteVerdict {
  const SiteVerdict({
    required this.tone,
    required this.summary,
    required this.strengths,
    required this.concern,
  });

  final VerdictTone tone;

  /// E.g. "Busy streets and customers who match; rent is the catch at 98%
  /// of your budget."
  final String summary;

  /// Factor ids that carry the score, best first (at most two).
  final List<String> strengths;

  /// The factor id that holds the score back most, if any is weak.
  final String? concern;

  String get headline => tone.headline;

  /// Score a factor must reach to count as a strength.
  static const strengthScore = 75.0;

  /// Score below which a factor is a concern.
  static const concernScore = 55.0;

  /// [context] (the user's space and budget) makes the rent concern
  /// specific; without it the wording stays general.
  static SiteVerdict of(ScoredLocation s, {ScoringContext? context}) {
    if (s.isGated) {
      return const SiteVerdict(
        tone: VerdictTone.blocked,
        summary:
            'Zoning does not allow this business here, so the rest of '
            'the score is moot until that changes.',
        strengths: [],
        concern: FactorIds.zoning,
      );
    }

    // Rank strengths by how much they add to the score, concerns by how
    // many points they cost. Zoning that passes is not a selling point.
    final strong =
        s.factors
            .where(
              (f) => f.score >= strengthScore && f.factorId != FactorIds.zoning,
            )
            .toList()
          ..sort((a, b) => b.contribution.compareTo(a.contribution));
    final weak = s.factors.where((f) => f.score < concernScore).toList()
      ..sort(
        (a, b) =>
            (b.weight * (100 - b.score)).compareTo(a.weight * (100 - a.score)),
      );

    final strengths = [for (final f in strong.take(2)) f.factorId];
    final concern = weak.isEmpty ? null : weak.first;

    final lift = s.survival.threeYear - s.survival.baselineThreeYear;
    final tone = switch (s.overall) {
      >= 78 when concern == null || lift > 0.08 => VerdictTone.strong,
      >= 68 => VerdictTone.good,
      >= 58 => VerdictTone.mixed,
      _ => VerdictTone.risky,
    };

    final pros = [for (final id in strengths) _strengthPhrase[id] ?? id];
    final con = concern == null ? null : _concernPhrase(concern, s, context);

    final String summary;
    if (pros.isEmpty && con == null) {
      summary =
          'Solid across the board, with no standout strength or weak spot.';
    } else if (pros.isEmpty) {
      summary = 'Nothing stands out, and $con.';
    } else {
      final lead = _capitalize(pros.join(' and '));
      summary = con == null ? '$lead, with no weak spots.' : '$lead; $con.';
    }

    return SiteVerdict(
      tone: tone,
      summary: summary,
      strengths: strengths,
      concern: concern?.factorId,
    );
  }

  static const _strengthPhrase = {
    FactorIds.demographics: 'locals who match your customers',
    FactorIds.income: 'incomes that fit your prices',
    FactorIds.competition: 'few direct rivals',
    FactorIds.competitorQuality: 'rivals that are easy to beat',
    FactorIds.densityTraffic: 'busy streets',
    FactorIds.safety: 'a safe area',
    FactorIds.spaceRent: 'rent well inside your budget',
  };

  static String _concernPhrase(
    FactorResult f,
    ScoredLocation s,
    ScoringContext? c,
  ) {
    final m = s.location.metrics;
    return switch (f.factorId) {
      FactorIds.demographics => 'the locals are not your usual customers',
      FactorIds.income => 'incomes are a poor fit for your prices',
      FactorIds.competition =>
        'watch the competition, ${m.competitorCount} within a mile',
      FactorIds.competitorQuality => 'nearby rivals are well rated',
      FactorIds.densityTraffic => 'foot traffic is light',
      FactorIds.safety => 'crime is above average',
      FactorIds.spaceRent => _rentPhrase(m, c),
      _ => '${f.label.toLowerCase()} is weak',
    };
  }

  static String _rentPhrase(LocationMetrics m, ScoringContext? c) {
    if (c == null) return 'the space or rent is a stretch';
    final shortfall = c.requiredSqFt - m.availableSqFt;
    final over = m.monthlyRent - c.monthlyBudget;
    if (over > 0) {
      return 'rent runs \$${_thousands(over.round())}/mo over your budget';
    }
    if (shortfall > 0) {
      return 'the space is ${_thousands(shortfall)} sq ft smaller than you need';
    }
    final share = (m.monthlyRent / c.monthlyBudget * 100).round();
    return 'rent takes $share% of your budget';
  }

  static String _thousands(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
