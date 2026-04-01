import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

/// A lightweight, animated choice chip that animates radius, colors, and size
/// when selected / disabled. It respects the surrounding `ChipTheme` for
/// colors and border side when available.
class AppChoiceChip extends StatelessWidget {
  final Widget? label;
  final Widget? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? disabledColor;
  final Color? borderColor;
  final Color? labelColor;
  final Duration duration;
  final Curve curve;
  final EdgeInsets padding;
  final bool hideLabelWhenUnselected;

  const AppChoiceChip({
    required this.selected,
    required this.onSelected,
    this.label,
    super.key,
    this.icon,
    this.backgroundColor,
    this.selectedColor,
    this.disabledColor,
    this.borderColor,
    this.labelColor,
    this.duration = kAnimationDuration,
    this.curve = Curves.easeInOutCubic,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    this.hideLabelWhenUnselected = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onSelected == null;
    final ChipThemeData chipTheme = ChipTheme.of(context);

    // Resolve background color using provided overrides, chip theme, or sensible defaults
    final Color resolvedBackground = disabled
        ? (disabledColor ??
              chipTheme.disabledColor ??
              context.appColors.disabledBackground)
        : selected
        ? (selectedColor ??
              chipTheme.selectedColor ??
              Theme.of(context).colorScheme.primary)
        : (backgroundColor ??
              chipTheme.backgroundColor ??
              Theme.of(context).colorScheme.surface);

    // Try to preserve a themed side if provided, otherwise fallback to transparent
    BorderSide side =
        chipTheme.side ?? const BorderSide(color: Colors.transparent);
    if (borderColor != null) side = BorderSide(color: borderColor!);

    final TextStyle baseStyle = selected
        ? (chipTheme.secondaryLabelStyle ??
              chipTheme.labelStyle ??
              Theme.of(context).textTheme.bodyLarge!)
        : (chipTheme.labelStyle ?? Theme.of(context).textTheme.bodyMedium!);
    final TextStyle labelStyle = baseStyle.copyWith(
      height: 1,
      color: labelColor ?? baseStyle.color,
    );

    // Compute a square icon box size based on the resolved label font size.
    final double iconBoxSize =
        (labelStyle.fontSize ??
            Theme.of(context).textTheme.bodyMedium?.fontSize ??
            14.0) *
        1.4;

    // Determine if label should be shown
    final bool showLabel = !hideLabelWhenUnselected || selected;

    final BorderRadius radius = BorderRadius.circular(12);

    return AnimatedContainer(
      duration: duration,
      curve: curve,
      decoration: BoxDecoration(
        color: resolvedBackground,
        borderRadius: selected ? radius : BorderRadius.circular(100),
        border: Border.fromBorderSide(side),
      ),
      child: AnimatedSize(
        duration: duration,
        curve: curve,
        alignment: Alignment.centerLeft,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: selected ? radius : BorderRadius.circular(100),
            onTap: disabled ? null : () => onSelected?.call(!selected),
            child: Padding(
              key: ValueKey<bool>(selected),
              padding: selected ? padding : const EdgeInsets.all(14),
              child: Row(
                spacing: showLabel ? 6 : 0,
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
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
                        child: SizedBox.square(
                          dimension: iconBoxSize,
                          child: Center(child: icon!),
                        ),
                      ),
                    ),

                  // Label with smooth show/hide animation
                  if (label != null)
                    AnimatedSize(
                      duration: duration,
                      curve: curve,
                      alignment: Alignment.centerLeft,
                      child: AnimatedSwitcher(
                        duration: duration,
                        switchInCurve: curve,
                        switchOutCurve: curve,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              final Animation<double> anim = CurvedAnimation(
                                parent: animation,
                                curve: curve,
                              );
                              return FadeTransition(
                                opacity: anim,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.96,
                                    end: 1.0,
                                  ).animate(anim),
                                  child: SizeTransition(
                                    sizeFactor: animation,
                                    axisAlignment: 0,
                                    axis: Axis.horizontal,
                                    fixedCrossAxisSizeFactor: 1.0,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                        child: showLabel
                            ? AnimatedDefaultTextStyle(
                                key: const ValueKey<bool>(true),
                                duration: duration,
                                curve: curve,
                                style: labelStyle,
                                child: label!,
                              )
                            : const SizedBox.shrink(key: ValueKey<bool>(false)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
