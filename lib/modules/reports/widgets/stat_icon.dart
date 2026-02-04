import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Small centered icon used in summary tiles.
class StatIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double dimension; // total square dimension for the icon area
  final double? iconSize; // explicit icon size (falls back to dimension * 0.75)

  const StatIcon(
    this.icon, {
    this.color,
    this.dimension = 18,
    this.iconSize,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color? resolvedColor = color ?? IconTheme.of(context).color;
    final double resolvedIconSize = iconSize ?? (dimension * 0.80);

    return Skeleton.keep(
      child: SizedBox.square(
        dimension: dimension,
        child: Center(
          child: FaIcon(icon, size: resolvedIconSize, color: resolvedColor),
        ),
      ),
    );
  }
}
