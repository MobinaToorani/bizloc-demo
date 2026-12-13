<div align="center">

# Bizloc: Location Intelligence Demo

**Find the perfect spot for your business, scored with data.**

A Flutter prototype of [Bizloc](https://bizlocapp.com): an app that analyzes potential business locations using demographics, competition, income, crime, zoning, space requirements and AI-estimated survival rates.

[**▶ Live demo**](https://mobinatoorani.github.io/bizloc-demo/) · [Source](https://github.com/mobinatoorani/bizloc-demo) · Built by **Mobina Tooranisama**

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart)
![Platforms](https://img.shields.io/badge/platforms-web%20%7C%20iOS%20%7C%20Android-13A89E)
[![Deploy](https://github.com/mobinatoorani/bizloc-demo/actions/workflows/deploy.yml/badge.svg)](https://github.com/mobinatoorani/bizloc-demo/actions/workflows/deploy.yml)

</div>

> **About the data:** every number in this demo is generated sample data made to look realistic (Houston neighborhoods are hand-tuned). The architecture is built so real data sources plug in without changing the UI or the scoring engine. See [Roadmap to real data](#roadmap-to-real-data).

---

## Why I built this

Bizloc's mission is to give entrepreneurs the kind of location analysis that used to require an expensive research firm. I built this demo to show how I would approach the Flutter side of that product: a clear user flow, explainable scoring, and code that is structured to grow from a prototype into a real app.

## Screenshots

| Search | Results & map | Location detail |
|---|---|---|
| ![Search](docs/screenshots/search.png) | ![Results](docs/screenshots/results.png) | ![Detail](docs/screenshots/detail.png) |

| Compare locations | Mobile |
|---|---|
| ![Compare](docs/screenshots/compare.png) | ![Mobile](docs/screenshots/mobile.png) |

## Features mapped to Bizloc

Every capability listed on bizlocapp.com is implemented and visible in the app:

| Bizloc promises… | Where it is in the demo |
|---|---|
| **City** | City picker on the search screen; Houston, Dallas, Austin, San Antonio, Atlanta |
| **Type of business** | 8 business types, each with its own customer profile, space needs and scoring weights |
| **Customer demographics** | Age-band chart and household mix on each location; scored against the business's target customer |
| **Population density** | On every result card and scored together with foot traffic |
| **Business competition** | Competitor count within 1 mile, competitors shown on the map, saturation score |
| **Competitor Google ratings** | List of nearby competitors with star ratings; weak incumbents count as opportunity |
| **Household income** | Median income on every card, scored against the ideal for the business type |
| **Square footage requirements** | Space slider (defaults to the typical size per business type), available space and estimated monthly rent per site |
| **Location score rating** | 0–100 score and A–F grade with a factor-by-factor breakdown that explains *why* |
| **AI-computed survival rates** | 1-, 3- and 5-year survival estimates compared with the industry baseline, plus the top drivers |
| **Potential area locations** | "Recommended locations" top picks, every candidate on the interactive map, and a side-by-side compare view |
| Crime rates & zoning | Safety factor; zoning acts as a hard gate with a clear warning |

**Also included:** an "adjust priorities" sheet (rankings re-sort live), filters, compare view with radar chart, a responsive layout for desktop and mobile, dark mode, and a one-tap "Houston coffee shop" quick start.

## How the score works

Each factor is an independent, testable class that returns a 0–100 score and a plain-English explanation:

| Factor | Idea |
|---|---|
| Customer demographics | How closely the area's age mix matches the business's target customers |
| Household income | Bell curve around the ideal income for the business (being below the ideal hurts more than being above it) |
| Business competition | Competitors per 10k residents vs. what the business type can absorb |
| Competitor ratings | Lower-rated incumbents mean under-served customers |
| Density & foot traffic | Closeness to the ideal density, blended with foot traffic |
| Safety | Inverse of the crime index |
| Space & rent | Estimated monthly rent for the required space vs. budget |
| Zoning | Pass/fail gate |

```
overall = Σ(weightᵢ × scoreᵢ) / Σ weightᵢ     → × 0.4 if zoning fails
```

Weights come from each business type (a daycare cares most about safety and families, a coffee shop about foot traffic), and users can adjust them.

**Survival estimate:** a logistic model anchored on industry baselines. A location score of 60 returns the industry average, and better locations shift the odds up. It sits behind an interface so a trained ML model can replace it without touching the UI.

## Architecture

```
presentation  →  application  →  domain  ←  data
 (widgets)       (Riverpod)      (pure Dart)  (mock / API)
```

```
lib/
├── app/            router, theme
├── domain/         entities, scoring engine, repository interfaces (no Flutter imports)
├── data/           mock repository (deterministic), API repository stub
├── application/    Riverpod notifiers: search form, results, weights, compare
└── presentation/   screens and reusable widgets
```

**Design choices worth noting:**

- **Strategy pattern + Open/Closed:** add a factor (parking, transit, visibility) by writing one class.
- **Dependency inversion:** UI depends on `LocationRepository` and `SurvivalEstimator` interfaces; swapping mock data for live APIs is a one-line provider change.
- **Pure domain layer:** the scoring engine has no Flutter dependency, so it is fast to unit-test and could run on a server.
- **Deterministic mock data:** the same search always gives the same results, on web and mobile.
- **Instant re-ranking:** scoring runs in memory, so moving a priority slider never re-fetches data.

**Stack:** Flutter, Dart 3, Riverpod, go_router, flutter_map (OpenStreetMap), fl_chart.

## Run locally

```bash
git clone https://github.com/mobinatoorani/bizloc-demo.git
cd bizloc-demo
flutter pub get
flutter run -d chrome          # or an iOS/Android device
flutter test                   # unit + widget tests
```

No API keys required. Map tiles come from OpenStreetMap.

## Tests

```bash
flutter analyze
flutter test --coverage        # 100+ unit and widget tests
```

- **Domain:** each factor's range and monotonicity, weights summing to 1, the zoning gate, weight overrides changing the ranking, survival equal to the baseline at a score of 60 and rising with the score.
- **Data:** the seeded generator is deterministic (locked values) and returns the expected counts.
- **Application:** changing a weight re-ranks without re-fetching; filters, compare and form state.
- **Widgets:** the full flow (city picker → business → analyze → recommended locations → detail with all 8 factors), the weight slider re-ordering the list, compare, loading / error + retry / empty states, phone vs. desktop layout, dark mode, and accessibility guidelines (tap targets, labels, contrast).
- Domain-layer line coverage is about 97%; CI fails below 80%.

## Implementation notes

- Built on Flutter stable 3.50 with Material from `package:material_ui`. Third-party packages still import the in-SDK Material, so the app wraps them in `MaterialUiCompatibilityBridge` (a migration aid, marked with a scoped lint ignore).
- `flutter_map` is pinned to 8.3.x because `flutter_map_marker_cluster` 8.2 does not compile against 8.4 yet.
- Search criteria live in the URL (`#/results?city=houston&type=coffee_shop&sqft=1800&budget=6000`), so every results, detail and compare page can be shared or refreshed.

## Deploy

Every push to `main` runs analysis and tests, builds Flutter web, and publishes to **GitHub Pages** via GitHub Actions (`.github/workflows/deploy.yml`).

- Project page: built with `--base-href /bizloc-demo/`
- Custom domain: add the domain to `web/CNAME`, point DNS at GitHub Pages (CNAME → `mobinatoorani.github.io`), set Settings → Pages → Source to **GitHub Actions**, enable **Enforce HTTPS**, and build with `--base-href /`.

## Roadmap to real data

| Demo today | Production source |
|---|---|
| Generated demographics, income, density | U.S. Census Bureau American Community Survey (ACS) API |
| Mock competitors and ratings | Google Places API (Nearby Search, ratings, review counts) |
| Crime index | City open-data portals / FBI Crime Data API |
| Zoning | Municipal zoning GIS layers |
| Rent & available space | Commercial listing feeds (e.g. LoopNet / CoStar partnerships) |
| Logistic survival model | Model trained on business open/close history (state registrations, Places "permanently closed") |
| In-app scoring | Same domain code, also run on a backend for saved reports |

**Next features:** user accounts and saved searches, PDF location reports, foot-traffic data, side-by-side city comparison, and push alerts when new listings match a saved search.

## Author

**Mobina Tooranisama**: Computer science background with a focus on object-oriented design and algorithms. I build quickly with modern AI-assisted workflows and care about clean, testable code.

- GitHub: [@mobinatoorani](https://github.com/mobinatoorani)

---

<sub>Unofficial demo built for an interview with Bizloc. "Bizloc" belongs to its owners. All data shown is sample data.</sub>
