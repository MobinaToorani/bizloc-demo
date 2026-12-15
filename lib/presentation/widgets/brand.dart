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
          Icon(Icons.location_on_outlined, color: scheme.primary, size: 22),
          const SizedBox(width: 2),
          Text(
            'bizloc',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'demo',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w400,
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
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(BizlocRadius.chip),
      ),
      child: Text(
        compact ? 'Sample data' : 'Sample data for demonstration',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A small, evenly spaced dot between two pieces of inline text. Drawn
/// rather than typed, because the font's middle dot sits off-center.
WidgetSpan separatorDot(BuildContext context) => WidgetSpan(
  alignment: PlaceholderAlignment.middle,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 7),
    child: Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        shape: BoxShape.circle,
      ),
    ),
  ),
);
