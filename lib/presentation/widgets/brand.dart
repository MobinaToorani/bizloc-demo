import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// The "bizloc" wordmark with a pin, used in app bars.
class BizlocLogo extends StatelessWidget {
  const BizlocLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Bizloc demo',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.location_on, color: scheme.secondary, size: 24),
          const SizedBox(width: 2),
          Text(
            'bizloc',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'demo',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks data as illustrative. Shown in footers and on the detail screen
/// so mock data is never presented as real.
class SampleDataBadge extends StatelessWidget {
  const SampleDataBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(BizlocRadius.chip),
      ),
      child: Text(
        compact ? 'Sample data' : 'Sample data for demonstration',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Footer with the sample-data notice and attribution.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const SampleDataBadge(),
              Text(
                'An unofficial demo built with Flutter. '
                'Map data © OpenStreetMap contributors.',
                style: style,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
