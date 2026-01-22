import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';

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
  Widget build(BuildContext context) => Column(children: children);
}

enum PatternGridTilePosition { first, middle, last, single }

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
  final PatternGridTilePosition position;

  const PatternGridTile({
    required this.title,
    required this.position,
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
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color effectiveIconColor =
        iconColor ?? (danger ? kRedColor : kTealColor);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            // height: 90,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white,
              border: Border(
                top:
                    position == PatternGridTilePosition.first ||
                        position == PatternGridTilePosition.single
                    ? const BorderSide(color: kLightGrayF2)
                    : BorderSide.none,
                left: const BorderSide(color: kLightGrayF2),
                right: const BorderSide(color: kLightGrayF2),
                bottom: const BorderSide(color: kLightGrayF2),
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(
                  position == PatternGridTilePosition.first || position == PatternGridTilePosition.single ? 16 : 0,
                ),
                bottom: Radius.circular(
                  position == PatternGridTilePosition.last || position == PatternGridTilePosition.single ? 16 : 0,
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
                    color: iconBackgroundColor ?? kLightGrayF2,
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
                            TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                              color: danger ? kRedColor : null,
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
                        (danger ? kRedColor : kDarkWhiteColor400),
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
                  color: danger ? kRedColor : kYellow,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: kBlackColor700,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  indicatorLabel ?? '!',
                  style: textTheme.labelSmall?.copyWith(
                    color: danger ? kWhiteColor : kBlackColor,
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
