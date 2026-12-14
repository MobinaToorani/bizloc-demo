import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/search_form_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/business_icons.dart';

/// "New analysis": pick a city, a business type, space and budget. Opens
/// as a full-screen modal over the map; "Show locations" replaces the
/// results underneath.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(searchFormProvider);
    final notifier = ref.read(searchFormProvider.notifier);
    final cities = ref.watch(citiesProvider);
    final types = ref.watch(businessTypesProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final criteria = form.toCriteria();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => _close(context),
        ),
        title: const Text('New analysis'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _StepLabel(number: 1, label: 'City'),
                  const SizedBox(height: 12),
                  cities.when(
                    data: (list) => _CityPicker(
                      cities: list,
                      selected: form.city,
                      onSelected: notifier.selectCity,
                    ),
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text('Could not load cities: $e'),
                  ),
                  const SizedBox(height: 32),
                  const _StepLabel(number: 2, label: 'Type of business'),
                  const SizedBox(height: 12),
                  types.when(
                    data: (list) => _BusinessGrid(
                      types: list,
                      selected: form.business,
                      onSelected: notifier.selectBusiness,
                    ),
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text('Could not load business types: $e'),
                  ),
                  const SizedBox(height: 32),
                  const _StepLabel(number: 3, label: 'Space and budget'),
                  const SizedBox(height: 12),
                  _SpaceAndBudget(form: form),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: scheme.surface,
        shape: Border(top: BorderSide(color: scheme.outlineVariant)),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      key: const Key('analyze-button'),
                      onPressed: criteria == null
                          ? null
                          : () => context.go(AppRoutes.home(criteria)),
                      child: const Text('Show locations'),
                    ),
                    if (criteria == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Pick a city and a business type to continue.',
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w400,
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
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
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
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.5)
            : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          side: BorderSide(
            color: selected ? accent : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            // Keep the content in place when the border thickens.
            padding: EdgeInsets.all(selected ? 13.5 : 14),
            child: Row(
              children: [
                Icon(
                  businessIcon(type.id),
                  size: 20,
                  color: selected ? accent : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Two lines reserved for every card, so descriptions
                      // are not cut off and cards in a row stay level.
                      SizedBox(
                        height: 34,
                        child: Text(
                          type.description,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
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
      padding: EdgeInsets.zero,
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
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        slider,
      ],
    );
  }
}
