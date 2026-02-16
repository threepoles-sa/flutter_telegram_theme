import 'package:flutter/material.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/widgets/entity_card.dart';

/// Generic grid that displays `items` using `itemBuilder` and shows
/// shimmer placeholders when `isLoading` is true.
///
/// Example usage:
/// ```dart
/// EntityGrid<Organization>(
///   isLoading: false,
///   items: organizations,
///   itemBuilder: (ctx, org) => EntityCard(
///     title: org.name,
///     // show branch address in subtitle when available
///     subtitle: org.defaultSalon?.placeGeometry?.address ?? org.defaultSalon?.name,
///     imageUrl: org.defaultSalon?.imagePath,
///     onTap: () => onSelect(org),
///   ),
/// )
/// ```
class EntityGrid<T> extends StatelessWidget {
  final bool isLoading;
  final int placeholderCount;
  final List<T>? items;
  final Widget Function(BuildContext, T) itemBuilder;
  final double minItemWidth;
  final int maxItemsPerRow;
  final double verticalGridSpacing;

  const EntityGrid({
    super.key,
    this.isLoading = false,
    this.placeholderCount = 8,
    this.items,
    required this.itemBuilder,
    this.minItemWidth = 100,
    this.maxItemsPerRow = kMaxItemsPerRowRGL,
    this.verticalGridSpacing = kVerticalGridSpacingRGL,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 12 / 9,
        children: List<Widget>.generate(
          placeholderCount,
          (_) => const EntityCard(loading: true, title: ''),
        ),
      );
    }

    final List<T> data = items ?? <T>[];

    return ResponsiveGridListBuilder(
      minItemWidth: minItemWidth,
      maxItemsPerRow: maxItemsPerRow,
      verticalGridSpacing: verticalGridSpacing,
      verticalGridMargin: kVerticalGridMargin,
      horizontalGridMargin: 0,
      gridItems: data
          .map((T item) => Builder(builder: (ctx) => itemBuilder(ctx, item)))
          .toList(),
      builder: (BuildContext context, List<Widget> children) =>
          ListView(physics: const BouncingScrollPhysics(), children: children),
    );
  }
}
