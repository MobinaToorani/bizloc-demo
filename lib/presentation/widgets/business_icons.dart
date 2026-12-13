import 'package:material_ui/material_ui.dart';

/// Material icon for each business type (icons, not emoji, so they render
/// the same on every platform without downloading fonts).
IconData businessIcon(String businessTypeId) => switch (businessTypeId) {
      'coffee_shop' => Icons.local_cafe_outlined,
      'restaurant' => Icons.restaurant_outlined,
      'fitness_studio' => Icons.fitness_center_outlined,
      'retail_boutique' => Icons.shopping_bag_outlined,
      'laundromat' => Icons.local_laundry_service_outlined,
      'daycare' => Icons.child_care_outlined,
      'auto_repair' => Icons.car_repair_outlined,
      'salon_barber' => Icons.content_cut_outlined,
      _ => Icons.storefront_outlined,
    };

/// Icon for each scoring factor.
IconData factorIcon(String factorId) => switch (factorId) {
      'demographics' => Icons.groups_outlined,
      'income' => Icons.payments_outlined,
      'competition' => Icons.storefront_outlined,
      'competitor_quality' => Icons.star_outline,
      'density_traffic' => Icons.directions_walk_outlined,
      'safety' => Icons.shield_outlined,
      'space_rent' => Icons.square_foot_outlined,
      'zoning' => Icons.gavel_outlined,
      _ => Icons.analytics_outlined,
    };
