# Bizloc demo

A Flutter prototype of [Bizloc](https://bizlocapp.com), the app that scores
places to open a business. Pick a city and a kind of business, and it ranks
individual addresses on eight factors, then estimates how likely a new
business there is to still be open after one, three and five years.

[Live demo](https://mobinatoorani.github.io/bizloc-demo/) |
[Walkthrough](https://mobinatoorani.github.io/bizloc-demo/walkthrough.html) |
[Source](https://github.com/mobinatoorani/bizloc-demo) |
Built by Mobina Tooranisama

[![Deploy](https://github.com/mobinatoorani/bizloc-demo/actions/workflows/deploy.yml/badge.svg)](https://github.com/mobinatoorani/bizloc-demo/actions/workflows/deploy.yml)

All numbers in the demo are generated sample data. Houston's neighborhoods are
tuned by hand so the results look plausible. Real data sources can replace the
generator without touching the UI or the scoring code; see
[Swapping in real data](#swapping-in-real-data).

## A two-minute tour

The app has a guided tour built in: press **Tour** above the recommended
locations, or open it with the
[tour already running](https://mobinatoorani.github.io/bizloc-demo/#/?tour=1).
The [walkthrough](https://mobinatoorani.github.io/bizloc-demo/walkthrough.html)
goes through every feature with screenshots and the reasoning behind each.

To look around on your own:

1. Open the [live demo](https://mobinatoorani.github.io/bizloc-demo/). It
   opens straight onto a coffee shop search in Houston.
2. The map shows all 59 candidate sites, colored by score; each cluster
   shows the best score inside it. The top three picks each come with a
   one-line verdict, such as "Strong pick. Busy streets and locals who
   match your customers; crime is above average."
3. Click a card or a pin. The map flies to the site and a card pops up
   with its verdict, survival odds, rent and competitors. On a keyboard,
   the arrow keys step through the sites.
4. Open **Priorities** and drag a slider (try Safety). The list re-sorts as
   you drag. **Sort** reorders the list by survival, rent or competition.
5. Open a site to see its score breakdown, 1, 3 and 5-year survival odds,
   nearby competitors and their ratings, rent against your budget, and
   zoning.
6. Press the compare button on two or three cards, then **Compare** at the
   bottom for a side-by-side table and a radar chart.
7. Tap the search field at the top (or press `/`) to start a new analysis:
   another city, business type, space or budget.

Every results, detail and compare screen has its own URL, so any of them
can be shared directly.

## Why I built it

Picking a site is the decision a new business can least afford to get wrong,
and the analysis behind it usually comes from a consultant. I wanted to show
how I would build the Flutter side of a product that does it instead: a short
flow from question to ranked answer, scores that explain themselves, and code
that can grow past a prototype.

## Screenshots

| Map and ranked list | New analysis | Location detail |
|---|---|---|
| ![Map and ranked list](docs/screenshots/results.png) | ![New analysis](docs/screenshots/search.png) | ![Detail](docs/screenshots/detail.png) |

| Compare | Phone |
|---|---|
| ![Compare](docs/screenshots/compare.png) | ![Phone](docs/screenshots/mobile.png) |

## Bizloc's features, and where they are

| Feature on bizlocapp.com | In the demo |
|---|---|
| City | City picker: Houston, Dallas, Austin, San Antonio, Atlanta |
| Type of business | 8 types, each with its own target customer, typical size and factor weights |
| Customer demographics | Age and household charts on each site, scored against the business's target customer |
| Population density | On every result card, scored together with foot traffic |
| Business competition | Competitors within 1 mile, shown on the map and scored for saturation |
| Competitor Google ratings | Nearby competitors with star ratings; weak incumbents count in the site's favor |
| Household income | Median income on every card, scored against the business's ideal range |
| Square footage | Space slider (starts at the typical size), plus available space and monthly rent per site |
| Location score | 0 to 100, shown against every other site in the search, with a factor-by-factor breakdown |
| AI survival rates | 1, 3 and 5-year odds against the industry baseline, with the biggest drivers |
| Potential locations | Top three picks, every candidate on the map, and a compare view |
| Crime and zoning | A safety factor, and zoning as a hard gate with a warning |

You can also change how much each factor matters (the list re-sorts as you
drag), filter by score and rent, compare up to three sites on a radar chart,
and switch to dark mode.

## How the score works

Each factor is its own class that returns a score from 0 to 100 and a sentence
explaining it.

| Factor | How it scores |
|---|---|
| Customer demographics | How closely the area's age mix matches the business's customers |
| Household income | A curve around the business's ideal income; falling short costs more than overshooting |
| Business competition | Competitors per 10,000 residents against what the business type can support |
| Competitor ratings | Lower-rated competitors mean customers who are not well served |
| Density and foot traffic | Distance from the ideal density, blended with foot traffic |
| Safety | The inverse of the crime index |
| Space and rent | Monthly rent for the space you need against your budget |
| Zoning | Pass or fail |

```
overall = sum(weight_i * score_i) / sum(weight_i), then x 0.4 if zoning fails
```

Default weights depend on the business: a daycare weighs safety and families
most, a coffee shop weighs foot traffic. You can change them on the results
page.

The survival estimate is a logistic model. A location score of 60 returns the
industry average and better scores raise the odds. It sits behind an interface,
so a model trained on real openings and closings could replace it without UI
changes.

## Design

It is built as an app, not a website: there is no landing page. It opens on
the map and the ranked list, the current search sits in a field at the top
(tap it to change the search in a full-screen form), and on a phone the list
is a sheet you pull up over a full-screen map.

The screens should read like a site report, not a dashboard template. The
typeface is [Overpass](https://overpassfont.org), an open font based on
Highway Gothic, the lettering on US road signs.

A score is a number over a short 0 to 100 strip. The strip marks this site in
its score color and every other site in the same search as a faint tick, so
you see a 72 next to the 58 other sites it beat or lost to rather than as a
grade on its own.

The palette is muted: a cool near-white page, charcoal text, and one dulled
road-sign blue for actions and selection. The map tiles are desaturated so
the score pins are the only strong color on it. Score colors are kept for
score data only (pins, strips and bars), and each keeps at least 4.5:1
contrast.

## Verdicts

Every site gets a one-line read: a headline (Strong pick, Worth a look,
Mixed, Risky, Not allowed here) and a sentence that names the two factors
carrying the score and the one holding it back. It is built from the
factor scores, so it always agrees with the numbers beside it, and it uses
the search itself: a rent problem reads "rent runs $1,950/mo over your
budget", not "rent is high". The logic is a small pure-Dart class
(`lib/domain/scoring/site_verdict.dart`) with its own tests; a trained
model could replace it without touching the screens.

## Performance

- While the app downloads, the page draws a skeleton of the app's own
  layout (in light or dark to match the system), so the first thing on
  screen already looks like the app rather than a loading spinner.
- Results load at once. The mock repository can simulate network latency,
  but the app runs without it (tests still cover the loading state).
- The ranked list only builds the cards near the screen, so 59 sites scroll
  and re-sort as cheaply as five.
- Score strips are one custom painter each, with no animation, so long
  lists stay cheap.
- The web build is compiled to WebAssembly (with a JavaScript fallback for
  older browsers), and only the four font weights in use are bundled.

Measured, not assumed: moving a priority slider re-scores and re-ranks all
59 sites in 0.53 ms (median; 1.03 ms p95) on a laptop, about 3% of a
60 Hz frame. CI fails a pull request if that p95 passes 5 ms. A second,
on-device benchmark records frame times while scrolling the list and
dragging a slider. See [benchmark/README.md](benchmark/README.md).

## Architecture

```
presentation  ->  application  ->  domain  <-  data
 (widgets)        (Riverpod)      (pure Dart)  (mock / API)
```

```
lib/
  app/            router, theme
  domain/         entities, scoring, repository interfaces (no Flutter imports)
  data/           deterministic mock repository, API repository stub
  application/    Riverpod notifiers: search form, results, weights, compare
  presentation/   screens and widgets
```

- New factors (parking, transit, visibility) are one class each, registered
  in `ScoreFactors.all`.
- The UI depends on the `LocationRepository` and `SurvivalEstimator`
  interfaces. Switching from mock data to an API is a provider override.
- The scoring code has no Flutter dependency, so it is quick to unit test and
  could run on a server.
- The mock data is seeded by city, neighborhood and site, so a search always
  returns the same results on web and mobile.
- Results are fetched once per search. Moving a priority slider re-scores in
  memory.

Stack: Flutter, Dart 3, Riverpod, go_router, flutter_map with OpenStreetMap
tiles, fl_chart.

## Run it

```bash
git clone https://github.com/mobinatoorani/bizloc-demo.git
cd bizloc-demo
flutter pub get
flutter run -d chrome          # or an iOS or Android device
```

No API keys needed.

## Tests

```bash
flutter analyze
flutter test --coverage
./tool/check_coverage.sh       # fails below 80% line coverage in lib/domain
```

The suite has 129 unit and widget tests, and CI runs all of them before
every deploy:

- Domain: each factor's range and direction, weights summing to 1, the zoning
  gate, weight changes re-ranking sites, survival equal to the baseline at a
  score of 60.
- Data: the seeded generator returns locked values and the expected counts.
- Application: changing a weight re-ranks without re-fetching; filters,
  compare and form state.
- Widgets: the full flow from city to detail, the weight slider re-ordering
  the list, compare, loading, error and empty states, phone and desktop
  layouts, the guided tour, dark mode, and accessibility checks for tap targets, labels and
  contrast.
- Release: the iPhone signing ID, version source and upload settings agree.

## Notes

- Built on Flutter 3.50 with Material from `package:material_ui`. Third-party
  packages still import the SDK's Material, so the app wraps them in
  `MaterialUiCompatibilityBridge`.
- `flutter_map` is pinned to 8.3.x because `flutter_map_marker_cluster` 8.2
  does not compile against 8.4 yet.
- Search criteria live in the URL
  (`#/?city=houston&type=coffee_shop&sqft=1800&budget=6000`), so every
  results, detail and compare screen can be shared or reloaded.

## Deploy

Each push to `main` runs analysis and tests, builds the web app with
`--base-href /bizloc-demo/` and publishes it to GitHub Pages
(`.github/workflows/deploy.yml`).

Every pull request also builds the Android release bundle and an unsigned
iOS release build, and runs the scoring benchmark
(`.github/workflows/mobile.yml`), so a native build break shows up on the
pull request instead of on release day.

### iPhone builds without a Mac

`codemagic.yaml` builds the iPhone app on a cloud Mac. Both workflows are
started by hand:

- `ios-check` makes an unsigned build and needs no Apple account.
- `ios-testflight` signs the app, picks the next build number and uploads to
  TestFlight. It needs an Apple Developer account, the app's numeric Apple ID
  in `APP_STORE_APPLE_ID`, and the four secrets listed in the file.

Submitting to App Review is left as a manual step in App Store Connect.

### Custom domain

For a custom domain, put it in `web/CNAME`, point a CNAME record at
`mobinatoorani.github.io`, set Settings > Pages > Source to GitHub Actions,
turn on Enforce HTTPS, and build with `--base-href /`.

## Swapping in real data

| Demo | Real source |
|---|---|
| Demographics, income, density | US Census Bureau American Community Survey API |
| Competitors and ratings | Google Places API (Nearby Search) |
| Crime index | City open-data portals, FBI Crime Data API |
| Zoning | Municipal zoning GIS layers |
| Rent and available space | Commercial listing feeds |
| Survival model | A model trained on business opening and closing history |

## Author

Mobina Tooranisama. Computer science, with most of my coursework in
object-oriented design and algorithms. I build quickly with AI tools and
care about clean, testable code.

GitHub: [@mobinatoorani](https://github.com/mobinatoorani)

Unofficial demo made for a job interview with Bizloc. "Bizloc" belongs to its
owners. All data shown is sample data.
