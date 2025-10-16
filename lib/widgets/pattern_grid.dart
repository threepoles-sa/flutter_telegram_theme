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
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    int index = 0;
    bool expectTwo = startWithTwo;
    while (index < children.length) {
      if (expectTwo) {
        final List<Widget> rowItems = children.skip(index).take(2).toList();
        index += rowItems.length;
        rows.add(
          Row(
            children: <Widget>[
              Expanded(child: rowItems[0]),
              if (rowItems.length == 2) SizedBox(width: spacing),
              if (rowItems.length == 2) Expanded(child: rowItems[1]),
            ],
          ),
        );
      } else {
        rows.add(children[index]);
        index += 1;
      }
      expectTwo = !expectTwo;
      if (index < children.length) {
        rows.add(SizedBox(height: spacing));
      }
    }
    return Column(children: rows);
  }
}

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
  const PatternGridTile({
    required this.title,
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
        iconColor ?? (danger ? kRedColor : kPrimaryColor);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: <BoxShadow>[
                const BoxShadow(
                  color: kBlackColor700,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBackgroundColor ?? kWhiteColor100,
                    shape: BoxShape.circle,
                  ),
                  child: iconWidget ?? Icon(icon, color: effectiveIconColor, size: 28),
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
                            textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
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
