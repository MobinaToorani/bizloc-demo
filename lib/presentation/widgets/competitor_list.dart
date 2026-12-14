import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../format.dart';

/// Nearby competitors with star ratings and review counts.
class CompetitorList extends StatelessWidget {
  const CompetitorList({
    super.key,
    required this.competitors,
    this.maxVisible = 8,
  });

  final List<Competitor> competitors;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (competitors.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No direct competitors within 1 mile.',
          style: text.bodyMedium,
        ),
      );
    }
    final shown = competitors.take(maxVisible).toList();
    return Column(
      children: [
        for (final c in shown)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 16,
              child: Text(
                c.name.substring(0, 1),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${c.distanceMiles.toStringAsFixed(2)} mi away'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StarRating(rating: c.rating),
                Text(
                  '${UiFormat.number(c.reviewCount)} reviews',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        if (competitors.length > shown.length)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '+ ${competitors.length - shown.length} more within 1 mile',
              style: text.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// Five stars filled to [rating], with the number.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating, this.size = 14});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFFB8935A);
    return Semantics(
      label: '${rating.toStringAsFixed(1)} out of 5 stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              rating >= i
                  ? Icons.star
                  : rating >= i - 0.5
                  ? Icons.star_half
                  : Icons.star_border,
              size: size,
              color: amber,
            ),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
