import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';

/// A reusable pattern grid that renders children in a repeating pattern:
/// two half-width tiles row, then one full-width tile row, repeating.
class PatternGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final bool startWithTwo;
  const PatternGrid({
    required this.children,
    super.key,
    this.spacing = 16,
    this.startWithTwo = true,
  });

  @override
  Widget build(BuildContext context) {
    // Compute positions for any PatternGridTile children that don't have a position set.
    final List<Widget> processed = <Widget>[];
    // Collect indexes of tiles
    final List<int> tileIndexes = <int>[];
    for (int i = 0; i < children.length; i++) {
      if (children[i] is PatternGridTile) {
        tileIndexes.add(i);
      }
    }

    for (int i = 0; i < children.length; i++) {
      final Widget child = children[i];
      if (child is PatternGridTile) {
        if (child.position == null) {
          final int tileIndex = tileIndexes.indexOf(i);
          final int tilesCount = tileIndexes.length;
          final PatternGridTilePosition pos = tilesCount == 1
              ? PatternGridTilePosition.single
              : (tileIndex == 0
                    ? PatternGridTilePosition.first
                    : (tileIndex == tilesCount - 1
                          ? PatternGridTilePosition.last
                          : PatternGridTilePosition.middle));

          processed.add(child.copyWithPosition(pos));
        } else {
          processed.add(child);
        }
      } else {
        processed.add(child);
      }
    }

    return Column(children: processed);
  }
}

enum PatternGridTilePosition { first, middle, last, single }

enum PatternGridTileBorderSide { top, left, right, bottom }

class PatternGridTile extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String title;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? iconBackgroundColor;
  final Color? trailingIconColor;
  final TextStyle? textStyle;
  final bool danger;
  final bool showIndicator;
  final String? indicatorLabel;
  final Widget? trailing;
  final Widget? titleWidget;
  final PatternGridTilePosition? position;
  final bool showTopBorder;
  final Set<PatternGridTileBorderSide>? borderSides;

  /// If provided, this border completely replaces the default side logic.
  final Border? border;

  const PatternGridTile({
    required this.title,
    this.position,
    this.iconWidget,
    this.icon,
    super.key,
    this.onTap,
    this.iconColor,
    this.backgroundColor,
    this.iconBackgroundColor,
    this.trailingIconColor,
    this.textStyle,
    this.danger = false,
    this.showIndicator = false,
    this.indicatorLabel,
    this.trailing,
    this.titleWidget,
    this.showTopBorder = false,
    this.borderSides,
    this.border,
  });

  PatternGridTile copyWithPosition(PatternGridTilePosition pos) =>
      PatternGridTile(
        title: title,
        position: pos,
        iconWidget: iconWidget,
        icon: icon,
        key: key,
        onTap: onTap,
        iconColor: iconColor,
        backgroundColor: backgroundColor,
        iconBackgroundColor: iconBackgroundColor,
        trailingIconColor: trailingIconColor,
        textStyle: textStyle,
        danger: danger,
        showIndicator: showIndicator,
        indicatorLabel: indicatorLabel,
        trailing: trailing,
        titleWidget: titleWidget,
        showTopBorder: showTopBorder,
        borderSides: borderSides,
      );

  @override
  Widget build(BuildContext context) {
    final AppColors colors = Theme.of(context).extension<AppColors>()!;
    final AppTextStyles textStyles = Theme.of(
      context,
    ).extension<AppTextStyles>()!;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color effectiveIconColor =
        iconColor ?? (danger ? colors.error : kTealColor);
    final Color borderColor = colors.outlineVariant;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            // height: 90,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: backgroundColor ?? colors.surface,
              border: Border(
                top: borderSides != null
                    ? (borderSides!.contains(PatternGridTileBorderSide.top)
                          ? BorderSide(color: borderColor)
                          : BorderSide.none)
                    : (showTopBorder ||
                              position == PatternGridTilePosition.first ||
                              position == PatternGridTilePosition.single
                          ? BorderSide(color: borderColor)
                          : BorderSide.none),
                left: borderSides != null
                    ? (borderSides!.contains(PatternGridTileBorderSide.left)
                          ? BorderSide(color: borderColor)
                          : BorderSide.none)
                    : BorderSide(color: borderColor),
                right: borderSides != null
                    ? (borderSides!.contains(PatternGridTileBorderSide.right)
                          ? BorderSide(color: borderColor)
                          : BorderSide.none)
                    : BorderSide(color: borderColor),
                bottom: borderSides != null
                    ? (borderSides!.contains(PatternGridTileBorderSide.bottom)
                          ? BorderSide(color: borderColor)
                          : BorderSide.none)
                    : BorderSide(color: borderColor),
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(
                  position == PatternGridTilePosition.first ||
                          position == PatternGridTilePosition.single
                      ? 16
                      : 0,
                ),
                bottom: Radius.circular(
                  position == PatternGridTilePosition.last ||
                          position == PatternGridTilePosition.single
                      ? 16
                      : 0,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  // padding: const EdgeInsets.all(10),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBackgroundColor ?? colors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child:
                      iconWidget ??
                      Icon(icon, color: effectiveIconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                      titleWidget ??
                      AutoSizeText(
                        title,
                        maxLines: 2,
                        wrapWords: false,
                        style:
                            textStyle ??
                            textStyles.subTitle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                              color: danger ? colors.error : colors.onSurface,
                            ),
                      ),
                ),
                if (showIndicator)
                  LoadingAnimationWidget.beat(color: kYellow, size: 24),
                kGap15,
                if (trailing != null)
                  trailing!
                else
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color:
                        trailingIconColor ??
                        (danger ? colors.error : colors.onSurfaceTertiary),
                  ),
              ],
            ),
          ),
          if (showIndicator)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: danger ? colors.error : kYellow,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  indicatorLabel ?? '!',
                  style: textTheme.labelSmall?.copyWith(
                    color: danger ? colors.surface : kBlackColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
