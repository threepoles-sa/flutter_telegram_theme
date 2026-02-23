import 'package:flutter/material.dart';


class ToggleOption extends StatelessWidget {
  final String title;
  final bool isSelected;
  final double? minWidth;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? activeTextColor;
  final Color? inactiveTextColor;
  final bool enableBorder;
  final BorderRadiusGeometry? borderRadius;

  /// Optional icon to show to the left of the title.
  final IconData? icon;

  /// Size of the icon, defaults to 18.
  final double iconSize;

  const ToggleOption({
    required this.title,
    this.isSelected = false,
    super.key,
    this.activeColor,
    this.inactiveColor,
    this.minWidth,
    this.enableBorder = false,
    this.borderRadius,
    this.activeTextColor,
    this.inactiveTextColor,
    this.icon,
    this.iconSize = 18.0,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color resolvedActiveColor = activeColor ?? colors.primary;
    final Color resolvedInactiveColor = inactiveColor ?? colors.surface;
    final Color resolvedActiveTextColor = activeTextColor ?? colors.onPrimary;
    final Color resolvedInactiveTextColor =
        inactiveTextColor ?? colors.onSurface.withValues(alpha: 0.5);

    return AnimatedContainer(
      constraints: BoxConstraints(minWidth: minWidth ?? 0, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      duration: kThemeAnimationDuration,
      decoration: BoxDecoration(
        color: isSelected ? resolvedActiveColor : resolvedInactiveColor,
        borderRadius: borderRadius,
        border: enableBorder
            ? Border.all(
                color: isSelected ? resolvedActiveColor : colors.outline,
              )
            : null,
      ),
      child: Center(
        child: icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    size: iconSize,
                    color: isSelected
                        ? resolvedActiveTextColor
                        : resolvedInactiveTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    title,
                    softWrap: true,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected
                          ? resolvedActiveTextColor
                          : resolvedInactiveTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            : Text(
                title,
                softWrap: true,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? resolvedActiveTextColor
                      : resolvedInactiveTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}
