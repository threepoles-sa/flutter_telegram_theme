import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// A card variant used to present a row of statistic tiles and an optional
/// "more" action below them. This mirrors the layout used in the
/// Reservation Website Management and Home summary sections.
class SummaryStatsCard extends StatelessWidget {
  final bool isShimmer;
  final List<SummaryStatTile> children;
  final Widget? moreButton;

  const SummaryStatsCard({
    required this.children,
    this.moreButton,
    this.isShimmer = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Skeletonizer(
    enabled: isShimmer,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kWhiteColor200),
      ),
      child: Column(
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              const double gap = 12;
              // subtract a small epsilon to avoid rounding-caused overflow
              final double itemWidth = (constraints.maxWidth - gap) / 2 - 0.5;

              final List<Widget> tiles = children
                  .map<Widget>(
                    (SummaryStatTile e) => SizedBox(width: itemWidth, child: e),
                  )
                  .toList();

              // If there's a moreButton and the number of tiles is odd,
              // place the moreButton into the grid as the last tile so it
              // fills the second column. Otherwise keep the existing
              // behavior of rendering the moreButton below the grid.
              if (moreButton != null && children.length.isOdd) {
                tiles.add(
                  SizedBox(
                    width: itemWidth,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12.0),
                        child: moreButton!,
                      ),
                    ),
                  ),
                );
              }

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                alignment: WrapAlignment.center,
                children: tiles,
              );
            },
          ),
          if (moreButton != null && children.length.isEven) ...<Widget>[
            const SizedBox(height: 18),
            moreButton!,
          ],
        ],
      ),
    ),
  );
}

class SummaryStatTile extends StatelessWidget {
  final Widget? iconWidget;
  final IconData? icon;
  final String value;
  final Widget? valueWidget;
  final String label;
  final String? subtitle;
  final Color? color;

  const SummaryStatTile({
    required this.value,
    required this.label,
    this.icon,
    this.iconWidget,
    this.valueWidget,
    this.subtitle,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    final Color containerColor = color != null
        ? color!.withOpacity(0.1)
        : colors.onTertiary;
    final Color iconColor = color ?? Colors.black;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      child: Row(
        spacing: 12,
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Skeleton.shade(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: iconWidget ?? Icon(icon, size: 18, color: iconColor),
                ),
              ),
            ),
          ),

          // Make the text area flexible so it doesn't force overflow
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                valueWidget != null
                    ? DefaultTextStyle(
                        style:
                            textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: colors.onSurface,
                            ) ??
                            TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: colors.onSurface,
                            ),
                        child: valueWidget!,
                      )
                    : AutoSizeText(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        minFontSize: 12,
                        style:
                            textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: colors.onSurface,
                            ) ??
                            TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: colors.onSurface,
                            ),
                      ),

                Skeleton.keep(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.tertiary,
                      height: 1,
                    ),
                  ),
                ),

                if (subtitle != null)
                  Skeleton.keep(
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.tertiary,
                        fontSize: (textTheme.bodySmall?.fontSize ?? 12) - 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
