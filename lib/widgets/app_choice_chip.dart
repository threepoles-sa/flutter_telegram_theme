import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';

/// A lightweight, animated choice chip that animates radius, colors, and size
/// when selected / disabled. It respects the surrounding `ChipTheme` for
/// colors and border side when available.
class AppChoiceChip extends StatelessWidget {
  final Widget label;
  final Widget? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Duration duration;
  final Curve curve;
  final EdgeInsets padding;
  final bool hideLabelWhenUnselected;

  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.icon,
    this.duration = kAnimationDuration,
    this.curve = Curves.easeInOutCubic,
    this.padding = const EdgeInsets.all(12),
    this.hideLabelWhenUnselected = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onSelected == null;
    final ChipThemeData chipTheme = ChipTheme.of(context);

    // Resolve background color using chip theme or sensible defaults
    final Color backgroundColor = disabled
        ? (chipTheme.disabledColor ??
              chipTheme.backgroundColor ??
              Colors.grey.shade300)
        : selected
        ? (chipTheme.selectedColor ?? Theme.of(context).colorScheme.primary)
        : (chipTheme.backgroundColor ?? Theme.of(context).colorScheme.surface);

    // Try to preserve a themed side if provided, otherwise fallback to transparent
    final BorderSide side =
        chipTheme.side ?? const BorderSide(color: Colors.transparent);

    final TextStyle labelStyle =
        (selected
                ? (chipTheme.secondaryLabelStyle ??
                      chipTheme.labelStyle ??
                      Theme.of(context).textTheme.bodyLarge!)
                : (chipTheme.labelStyle ??
                      Theme.of(context).textTheme.bodyMedium!))
            .copyWith(height: 1);

    // Determine if label should be shown
    final bool showLabel = !hideLabelWhenUnselected || selected;

    final BorderRadius radius = BorderRadius.circular(8);

    return AnimatedContainer(
      duration: duration,
      curve: curve,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: selected ? radius : BorderRadius.circular(100),
        border: Border.fromBorderSide(side),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: selected ? radius : BorderRadius.circular(100),
          onTap: disabled ? null : () => onSelected?.call(!selected),
          child: Padding(
            padding: padding,
            child: Row(
              spacing: 6,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Icon with fade animation
                if (icon != null)
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: curve,
                    style: labelStyle,
                    child: IconTheme(
                      data: IconThemeData(
                        color: labelStyle.color,
                        size: labelStyle.fontSize,
                      ),
                      child: icon!,
                    ),
                  ),

                // Label with smooth show/hide animation
                AnimatedSize(
                  duration: duration,
                  curve: curve,
                  alignment: Alignment.centerLeft,
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: curve,
                    switchOutCurve: curve,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) =>
                            FadeTransition(
                              opacity: animation,
                              child: SizeTransition(
                                sizeFactor: animation,
                                child: child,
                              ),
                            ),
                    child: showLabel
                        ? AnimatedDefaultTextStyle(
                            duration: duration,
                            curve: curve,
                            style: labelStyle,
                            child: label,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
