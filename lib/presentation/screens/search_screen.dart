import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/search_form_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/brand.dart';
import '../widgets/business_icons.dart';
import '../widgets/score_ring.dart';
import '../widgets/theme_toggle.dart';

/// Landing page and search form.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  Future<void> _quickStart(BuildContext context, WidgetRef ref) async {
    const criteria = SearchFormNotifier.quickStartCriteria;
    final ok = await ref
        .read(searchFormProvider.notifier)
        .applyCriteria(criteria);
    if (ok && context.mounted) {
      await context.push(AppRoutes.results(criteria));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const BizlocLogo(),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Hero(onQuickStart: () => _quickStart(context, ref)),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: const Padding(
                  padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: _SearchForm(),
                ),
              ),
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onQuickStart});

  final VoidCallback onQuickStart;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final text = Theme.of(context).textTheme;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find the best spot for your next business',
          style: (wide ? text.displaySmall : text.headlineMedium)?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Bizloc scores every candidate site on customer demographics, '
          'competition, income, rent, safety and zoning, estimates how '
          'likely a new business is to survive there, and explains why.',
          style: text.titleMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.88),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              key: const Key('quick-start'),
              style: FilledButton.styleFrom(
                backgroundColor: BizlocColors.amber,
                foregroundColor: BizlocColors.navy,
              ),
              onPressed: onQuickStart,
              icon: const Icon(Icons.bolt),
              label: const Text('Try Houston coffee shop'),
            ),
            Text(
              'One tap fills the form and runs the analysis.',
              style: text.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BizlocColors.navy, Color(0xFF12456B), Color(0xFF0F7F78)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: wide ? 56 : 32,
            ),
            child: wide
                ? Row(
                    children: [
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: 48),
                      const Expanded(flex: 4, child: _HeroPreview()),
                    ],
                  )
                : copy,
          ),
        ),
      ),
    );
  }
}

/// A decorative example card that shows what a result looks like.
class _HeroPreview extends StatelessWidget {
  const _HeroPreview();

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Customer fit', 0.92, Icons.groups_outlined),
      ('Competition', 0.78, Icons.storefront_outlined),
      ('Foot traffic', 0.88, Icons.directions_walk_outlined),
      ('Rent vs. budget', 0.64, Icons.square_foot_outlined),
    ];
    return ExcludeSemantics(
      child: Card(
        elevation: 8,
        color: Theme.of(context).colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ScoreRing(score: 84, size: 72),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Example result',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(
                          '3-year survival 74%',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Industry average 58%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final (label, value, icon) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(icon, size: 18),
                      const SizedBox(width: 8),
                      SizedBox(width: 110, child: Text(label)),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            color: BizlocColors.forScore(value * 100),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchForm extends ConsumerWidget {
  const _SearchForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(searchFormProvider);
    final notifier = ref.read(searchFormProvider.notifier);
    final cities = ref.watch(citiesProvider);
    final types = ref.watch(businessTypesProvider);
    final text = Theme.of(context).textTheme;
    final criteria = form.toCriteria();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Analyze a location',
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Tell us where and what. We rank specific sites, not just '
          'neighborhoods.',
          style: text.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        const _StepLabel(number: 1, label: 'City'),
        const SizedBox(height: 8),
        cities.when(
          data: (list) => _CityPicker(
            cities: list,
            selected: form.city,
            onSelected: notifier.selectCity,
          ),
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Could not load cities: $e'),
        ),
        const SizedBox(height: 28),
        const _StepLabel(number: 2, label: 'Type of business'),
        const SizedBox(height: 8),
        types.when(
          data: (list) => _BusinessGrid(
            types: list,
            selected: form.business,
            onSelected: notifier.selectBusiness,
          ),
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Could not load business types: $e'),
        ),
        const SizedBox(height: 28),
        const _StepLabel(number: 3, label: 'Space and budget'),
        const SizedBox(height: 8),
        _SpaceAndBudget(form: form),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('analyze-button'),
                onPressed: criteria == null
                    ? null
                    : () => context.push(AppRoutes.results(criteria)),
                icon: const Icon(Icons.travel_explore),
                label: const Text('Analyze locations'),
              ),
            ),
          ],
        ),
        if (criteria == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Pick a city and a business type to continue.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      header: true,
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: scheme.secondary,
            foregroundColor: scheme.onSecondary,
            child: Text(
              '$number',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CityPicker extends StatelessWidget {
  const _CityPicker({
    required this.cities,
    required this.selected,
    required this.onSelected,
  });

  final List<City> cities;
  final City? selected;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<City>(
      key: const Key('city-picker'),
      initialSelection: selected,
      expandedInsets: EdgeInsets.zero,
      enableFilter: true,
      requestFocusOnTap: true,
      leadingIcon: const Icon(Icons.location_city_outlined),
      trailingIcon: const Icon(
        Icons.arrow_drop_down,
        semanticLabel: 'Show cities',
      ),
      hintText: 'Search a city',
      menuHeight: 320,
      onSelected: (city) {
        if (city != null) onSelected(city);
      },
      dropdownMenuEntries: [
        for (final c in cities)
          DropdownMenuEntry(
            value: c,
            label: c.displayName,
            leadingIcon: const Icon(Icons.place_outlined, size: 18),
          ),
      ],
    );
  }
}

class _BusinessGrid extends StatelessWidget {
  const _BusinessGrid({
    required this.types,
    required this.selected,
    required this.onSelected,
  });

  final List<BusinessProfile> types;
  final BusinessProfile? selected;
  final ValueChanged<BusinessProfile> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720
            ? 4
            : constraints.maxWidth >= 420
            ? 3
            : 2;
        const spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final t in types)
              SizedBox(
                width: width,
                child: _BusinessCard(
                  type: t,
                  selected: t == selected,
                  onTap: () => onSelected(t),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final BusinessProfile type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = selected ? scheme.secondary : scheme.outlineVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: '${type.name}. ${type.description}',
      excludeSemantics: true,
      child: Material(
        key: Key('business-${type.id}'),
        color: selected
            ? scheme.secondary.withValues(alpha: 0.10)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.secondary
                        : scheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    businessIcon(type.id),
                    color: selected ? scheme.onSecondary : scheme.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        type.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle, color: scheme.secondary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpaceAndBudget extends ConsumerWidget {
  const _SpaceAndBudget({required this.form});

  final SearchFormState form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(searchFormProvider.notifier);
    final business = form.business;
    final text = Theme.of(context).textTheme;
    final hintStyle = text.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SliderRow(
              icon: Icons.square_foot_outlined,
              label: 'Space needed',
              value: '${UiFormat.number(form.requiredSqFt)} sq ft',
              slider: Slider(
                key: const Key('sqft-slider'),
                value: form.requiredSqFt.toDouble(),
                min: SearchFormNotifier.minSqFt.toDouble(),
                max: SearchFormNotifier.maxSqFt.toDouble(),
                divisions:
                    (SearchFormNotifier.maxSqFt - SearchFormNotifier.minSqFt) ~/
                    50,
                label: '${UiFormat.number(form.requiredSqFt)} sq ft',
                semanticFormatterCallback: (v) =>
                    '${UiFormat.number(v)} square feet',
                onChanged: (v) => notifier.setRequiredSqFt(v.round()),
              ),
            ),
            Text(
              business == null
                  ? 'Pick a business type to see its typical size.'
                  : 'Typical ${business.name.toLowerCase()}: '
                        '${UiFormat.number(business.typicalSqFt)} sq ft',
              style: hintStyle,
            ),
            const SizedBox(height: 16),
            _SliderRow(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Monthly rent budget',
              value: '${UiFormat.money(form.monthlyBudget)} / mo',
              slider: Slider(
                key: const Key('budget-slider'),
                value: form.monthlyBudget,
                min: SearchFormNotifier.minBudget,
                max: SearchFormNotifier.maxBudget,
                divisions:
                    ((SearchFormNotifier.maxBudget -
                                SearchFormNotifier.minBudget) /
                            250)
                        .round(),
                label: UiFormat.money(form.monthlyBudget),
                semanticFormatterCallback: (v) =>
                    '${UiFormat.money(v)} per month',
                onChanged: notifier.setMonthlyBudget,
              ),
            ),
            Text(
              'Sites over budget or smaller than you need are flagged.',
              style: hintStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.slider,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        slider,
      ],
    );
  }
}
