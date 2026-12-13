# Bizloc Demo

Flutter app (web first, also iOS and Android) that scores candidate business
locations. All data is generated sample data. Live:
https://mobinatoorani.github.io/bizloc-demo/

## Commands

```bash
flutter pub get
flutter analyze                      # must report no issues
flutter test --coverage              # all must pass
./tool/check_coverage.sh             # lib/domain line coverage >= 80%
dart format lib test
flutter run -d chrome
```

Pushing to `main` runs `.github/workflows/deploy.yml`: analyze, test,
coverage gate, build with `--base-href /bizloc-demo/`, deploy to GitHub Pages.

## Architecture rules

- Layers: `presentation -> application -> domain <- data`.
- `lib/domain/` is pure Dart: never import Flutter or material there.
- Scoring factors implement `ScoreFactor` in `lib/domain/scoring/factors/`
  and are registered in `ScoreFactors.all`. Zoning is a `ScoreGate` (x0.4).
- Riverpod 3 without code generation. Results are fetched once per search;
  weight changes re-score in memory.
- Mock data is deterministic (seeded by city, neighborhood and site). Tests
  lock specific values in `test/data/`, so changing the generator means
  updating those tests on purpose.
- Material comes from `package:material_ui/material_ui.dart`, not
  `package:flutter/material.dart`.
- `flutter_map` is pinned to 8.3.x for `flutter_map_marker_cluster`
  compatibility. Do not upgrade one without the other.

## Conventions

- Widget keys used by tests (`quick-start`, `city-picker`, `business-*`,
  `analyze-button`, `top-pick-*`, `location-card-*`, `weight-slider-*`,
  `factor-row-*`, `compare-*`) are an API: search `test/` before renaming.
- Keep accessibility: semantics labels, 48 px tap targets, text contrast
  (checked in `test/widget/accessibility_test.dart`).
- Conventional commit messages (`feat(scope): ...`, `fix: ...`, `test: ...`).
- `web/index.html` must stay pure ASCII. Use HTML entities, and run
  `grep -o '[^\x00-\x7F]' web/index.html` before committing (it must print nothing).

## Skills

- `/deslopify-design`: audit and fix generic AI-looking UI.
- `/deslopify-ai`: remove AI-sounding copy and code slop.
