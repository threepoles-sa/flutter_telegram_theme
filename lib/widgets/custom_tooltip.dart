import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class CustomTooltip extends StatelessWidget {
  final String? message;
  final Duration? showDuration;
  final Color backgroundColor;
  final double? size;

  /// Whether the tooltip's arrow should prefer to be drawn below the tooltip or above it. Defaults to true.
  final bool preferBelow;
  final Widget? icon;
  final InlineSpan? messageChild;
  final EdgeInsetsGeometry margin;

  /// Optional key forwarded to the internal Tooltip widget so callers can
  /// programmatically show the tooltip via `tooltipKey.currentState?.ensureTooltipVisible()`.
  final Key? tooltipKey;

  const CustomTooltip({
    super.key,
    this.tooltipKey,
    this.message,
    this.messageChild,
    this.showDuration,
    this.backgroundColor = kPrimaryColor100,
    this.preferBelow = true,
    this.size,
    this.icon,
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme appTextTheme = context.textTheme;

    return Tooltip(
      key: tooltipKey,
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: preferBelow,
      showDuration: showDuration,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: kCardBorderColor),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      richMessage:
          messageChild ??
          TextSpan(style: appTextTheme.bodyMedium, text: message),
      child: icon ?? Icon(Icons.info_outline, size: size, color: Colors.grey),
    );
  }
}
