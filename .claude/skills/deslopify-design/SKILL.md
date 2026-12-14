---
name: deslopify-design
description: Audit and fix UI that looks generically AI-generated (template gradients, sparkle icons, card-everything layouts, uniform radii and shadows, badge spam, weak hierarchy) in this Flutter app. Use when asked to deslopify, de-AI, polish or "make it look designed" for a screen or widget, or before taking README screenshots.
---

# Deslopify design

Goal: the app should look like a product a designer made for Bizloc, not a
template. Fix what reads as default or generic; keep what carries meaning.

## 1. Look before judging

Build and look at the real screen at both sizes. Never judge from code alone.

```bash
flutter build web --release --base-href /
cd build/web && python3 -m http.server 8765   # then open http://127.0.0.1:8765
```

Check 1280x800 and 390x844, light and dark. Routes:
`#/`, `#/results?city=houston&type=coffee_shop&sqft=1800&budget=6000`,
`#/location/houston-downtown-1?...same query`, `#/compare?...&ids=a,b,c`.

## 2. Find the slop

Go through every item and write down where you see it (file:line plus a
screenshot note):

| Tell | What it looks like here | Fix direction |
|---|---|---|
| Template hero | Gradient band, big centered headline, fake "example result" card | Left-aligned text on the page background with generous space; show real product content |
| Decorative AI icons | `Icons.auto_awesome` sparkles on "Recommended", "AI" in every label | Use icons that mean something (trophy, pin) and say "AI" once, where the model is explained |
| Card soup | Every section in a bordered card with the same radius | Use cards only for things you can pick or compare; use spacing and dividers for sections |
| Uniform styling | Radius 16 everywhere, same shadow on everything, every chip outlined | Have a small scale (4/8/12/16) and use each value for a reason |
| Badge and chip spam | Sample data badge, grade badge, rank badge and warning icon all competing | One primary signal per card (the score); demote the rest |
| Flat hierarchy | Many bold texts of similar size; w800 everywhere | At most 3 text levels per view; w800 only for the score and page title |
| Rainbow color | Score colors used for decoration, not only meaning | Muted neutrals plus the one sage-teal accent for UI; A-F colors only for score data |
| Centered everything | Centered empty states, headers, short paragraphs | Left-align reading content |
| Filler text | Subtitles that repeat the title ("Ranked by location score") | Delete or replace with something the user can act on |
| Fake precision | 73.0%, "+4 pts" on every line | Round; show drivers only where they change a decision |

## 3. Rules for this codebase

- Colors come from `BizlocColors` and `Theme.of(context).colorScheme` in
  `lib/app/theme.dart`. No new hex literals in widgets.
- Spacing is in multiples of 4. Prefer 8, 12, 16 and 24.
- Score colors (`BizlocColors.forScore`) are only for score data: pins, rings, factor bars.
- Keep accessibility intact: semantics labels, 48 px tap targets, contrast. Do
  not remove `Semantics` wrappers while restyling.
- Keep widget keys that tests use (`quick-start`, `top-pick-1`,
  `location-card-*`, `weight-slider-*`, `factor-row-*` and others). Search
  `test/` before renaming anything.

## 4. Fix, then prove it

1. Make the smallest changes that remove the tells, one screen at a time.
2. `dart format lib test && flutter analyze && flutter test`. All must pass.
   `test/widget/accessibility_test.dart` checks contrast and tap targets.
3. Rebuild and screenshot the same views again. Compare them before and after,
   and list what changed and why.
4. If the change is visible in the README, update `docs/screenshots/`
   (1280x800, mobile 390x844).
