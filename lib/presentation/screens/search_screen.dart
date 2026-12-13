import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/search_form_notifier.dart';
import '../../domain/entities/entities.dart';
import '../../domain/scoring/factors/factors.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/brand.dart';
import '../widgets/business_icons.dart';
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
                  padding: EdgeInsets.fromLTRB(24, 40, 24, 0),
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
          'Pick the block before you sign the lease.',
          style: (wide ? text.displayMedium : text.headlineLarge)?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Choose a city and a kind of business. Bizloc ranks individual '
            'addresses on eight factors and estimates how likely a new '
            'business there is to still be open in three years.',
            style: text.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              key: const Key('quick-start'),
              style: FilledButton.styleFrom(
                backgroundColor: BizlocColors.amber,
                foregroundColor: BizlocColors.navy,
              ),
              onPressed: onQuickStart,
              child: const Text('Try Houston coffee shop'),
            ),
            Text(
              'Fills the form and runs it.',
              style: text.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ],
    );

    return ColoredBox(
      color: BizlocColors.navy,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, wide ? 64 : 36, 24, 40),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: 64),
                      const Expanded(flex: 4, child: _FactorIndex()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      copy,
                      const SizedBox(height: 40),
                      const _FactorIndex(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The real list of what gets scored, read from the factor registry, so
/// the landing page shows the method instead of a made-up result.
class _FactorIndex extends StatelessWidget {
  const _FactorIndex();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rule = BorderSide(color: Colors.white.withValues(alpha: 0.18));
    final rows = [
      for (final f in ScoreFactors.all) f.label,
      '3-year survival odds',
    ];
    return Semantics(
      label: 'Each site is scored on ${rows.join(', ')}.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Each site is scored on',
            style: text.titleSmall?.copyWith(color: BizlocColors.amber),
          ),
          const SizedBox(height: 8),
          for (final label in rows)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(border: Border(top: rule)),
              child: Text(
                label,
                style: text.bodyLarge?.copyWith(color: Colors.white),
              ),
            ),
        ],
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
        Text('Analyze a location', style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Bizloc ranks individual addresses, not whole neighborhoods.',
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
                icon: const Icon(Icons.arrow_forward),
                iconAlignment: IconAlignment.end,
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
    final style = Theme.of(context).textTheme.titleMedium;
    return Semantics(
      header: true,
      label: 'Step $number: $label',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$number',
              style: style?.copyWith(
                color: scheme.secondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(label, style: style),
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
    final accent = scheme.primary;
    return Semantics(
      selected: selected,
      button: true,
      label: '${type.name}. ${type.description}',
      excludeSemantics: true,
      child: Material(
        key: Key('business-${type.id}'),
        color: selected ? accent.withValues(alpha: 0.06) : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          side: BorderSide(
            color: selected ? accent : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            // Keep the content in place when the border thickens.
            padding: EdgeInsets.all(selected ? 11 : 12),
            child: Row(
              children: [
                Icon(
                  businessIcon(type.id),
                  color: selected ? accent : scheme.onSurfaceVariant,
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
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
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

    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SliderRow(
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
            'Sites that cost more or are smaller than this get flagged.',
            style: hintStyle,
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.slider,
  });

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
