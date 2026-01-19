import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

/// A lightweight, animated choice chip that animates radius and colors
/// when selected / disabled. It respects the surrounding `ChipTheme` for
/// colors and border side when available.
class AppChoiceChip extends StatelessWidget {
  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Duration duration;
  final Curve curve;
  final EdgeInsets padding;

  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.duration = kAnimationDuration,
    this.curve = Curves.linear,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

    // Radius and shape depend on selected/disabled state as requested
    // - disabled: circular shape (no borderRadius)
    // - selected: use `kDefaultRadius` + rectangle
    // - default: small rounded rectangle
    // final BorderRadius borderRadius = selected
    //     ? kDefaultRadius
    //     : BorderRadius.circular(400);

    final TextStyle labelStyle = (selected
        ? (chipTheme.secondaryLabelStyle ??
              chipTheme.labelStyle ??
              Theme.of(context).textTheme.bodyLarge!)
        : (chipTheme.labelStyle ?? Theme.of(context).textTheme.bodyMedium!));

    return InkWell(
      // borderRadius: borderRadius,
      onTap: disabled ? null : () => onSelected?.call(!selected),
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: selected ? kDefaultRadius : BorderRadius.circular(100),
          border: Border.fromBorderSide(side),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: curve,
            style: labelStyle,
            child: label,
          ),
        ),
      ),
    );
  }
}
