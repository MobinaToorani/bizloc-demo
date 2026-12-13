---
name: deslopify-ai
description: Remove AI-sounding writing and AI-style code slop from this repo - UI strings, README, commit messages, comments and Dart code. Use when asked to deslopify, de-AI, humanize, tighten copy, or clean up generated code before a commit or PR.
---

# Deslopify AI writing and code

Two passes: **copy** (what people read) and **code** (what reviewers read).
Change only what is actually sloppy. Clear, plain text stays.

## Pass 1: copy

Where: user-facing strings in `lib/presentation/**`, `README.md`,
`web/index.html` (meta description and title), and commit and PR text.

Rewrite on sight:

- Hype words: delve, seamless, leverage, unlock, empower, robust, cutting-edge,
  game-changer, elevate, supercharge, effortless, harness, comprehensive,
  revolutionize, "powered by AI".
- Set phrases: "In today's fast-paced world", "Whether you're X or Y",
  "not just X, but Y", "It's worth noting", "Let's dive in", "At its core".
- Reflexive triplets ("fast, simple, and powerful"). Keep a list only when
  all three items are true and specific.
- Em-dash chains, exclamation marks, emoji bullets, Title Case Headings.
- Vague claims. Replace them with the concrete thing: "scores 59 Houston sites
  on 8 factors" instead of "comprehensive location insights".
- Hedging stacked on hedging ("may potentially help").

Voice for this app: short and concrete, second person, numbers over
adjectives. Keep "Sample data" disclosures and the survival-model disclaimer.
They are honesty, not filler.

## Pass 2: code

Where: `lib/**`, `test/**`, `tool/**`.

- Comments that restate the code (`// increment i`), banner comments, or
  "This function..." docs on obvious one-liners. Keep comments that explain
  *why* (for example the flutter_map pin or the compatibility bridge).
- Defensive code with no reachable failure: try/catch that only rethrows or
  prints, null checks on non-nullable values, `?? ''` on values that are never
  null.
- Speculative abstraction: an interface with one implementation and no test
  double, config options nobody sets, unused parameters.
- Dead code: unused imports, private members, `print`, commented-out blocks,
  TODO stubs with no owner.
- Generic names: `data`, `item`, `handleClick`, `helper`, `utils`. Name them
  for what they are in the domain.
- Tests that assert nothing meaningful (`expect(widget, isNotNull)`).

Do not break the architecture rules in `CLAUDE.md`: no Flutter imports in
`lib/domain/`, and keep the widget keys the tests rely on.

## Verify

```bash
dart format lib test && flutter analyze && flutter test --coverage && ./tool/check_coverage.sh
```

Report what you changed, grouped as copy or code, with file:line and one
line of reason each. Do not list what you looked at and kept.
