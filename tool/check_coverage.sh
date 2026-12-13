#!/usr/bin/env bash
# Fails when line coverage of lib/domain in coverage/lcov.info is below
# the threshold (default 80). Run `flutter test --coverage` first.
set -euo pipefail
threshold="${1:-80}"
awk -v t="$threshold" '
  /^SF:/ { in_domain = index($0, "SF:lib/domain/") == 1 }
  in_domain && /^DA:/ { split($0, a, ","); total++; if (a[2] > 0) hit++ }
  END {
    if (total == 0) { print "No domain coverage data found"; exit 1 }
    pct = 100 * hit / total
    printf "Domain line coverage: %.1f%% (%d/%d), threshold %d%%\n", pct, hit, total, t
    exit (pct < t)
  }' coverage/lcov.info
