import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

/// Renders a row of 5 stars based on the given [rating] (0–5).
///
/// Supports half-star rendering for fractional values.
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  const RatingStars({
    required this.rating,
    this.size = 20,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = context.appColors.warning;
    final Color inactiveColor = context.appColors.onSurfaceDisabled;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (int index) {
        final double starValue = index + 1.0;
        final Widget icon;
        if (rating >= starValue) {
          icon = Icon(Icons.star_rounded, color: activeColor, size: size);
        } else if (rating >= starValue - 0.5) {
          icon = Icon(Icons.star_half_rounded, color: activeColor, size: size);
        } else {
          icon = Icon(Icons.star_rounded, color: inactiveColor, size: size);
        }

        return SizedBox(
          width: size - 4, // Decrease spacing by reducing child width
          child: icon,
        );
      }),
    );
  }
}
