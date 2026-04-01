import 'dart:math' as math;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:skeletonizer/skeletonizer.dart';

@immutable
class IndicatorButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final String text;
  final String onLoadingText;
  final Alignment alignment;

  // If true, the button will change button color
  final bool isEnabled;
  final double buttonRadius;

  final double maxWidth;
  final Color? bgColor;
  final Color? textColor;
  final bool outlined;
  final Color? borderColor;
  final Widget? icon;
  final double? height;

  const IndicatorButton({
    required this.onPressed,
    required this.isLoading,
    required this.text,
    super.key,
    this.alignment = Alignment.bottomCenter,
    this.isEnabled = true,
    this.buttonRadius = kBorderRadius,
    this.onLoadingText = '',
    this.maxWidth = double.maxFinite,
    this.bgColor,
    this.outlined = false,
    this.borderColor,
    this.icon,
    this.textColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    // Determine colors from theme when not explicitly provided
    final bool effectivelyEnabled = isEnabled && !isLoading;

    final Color resolvedBg =
        bgColor ??
        (outlined
            ? (theme.outlinedButtonTheme.style?.backgroundColor?.resolve(
                    <WidgetState>{},
                  ) ??
                  AppPalette.transparent)
            : context.appColors.onSurface);
    final Color resolvedBorder = borderColor ?? (outlined ? (bgColor ?? context.appColors.onSurface) : resolvedBg);
    final Color resolvedOnBg = textColor ?? context.appColors.surface;
    final Color resolvedOutlinedText = textColor ?? resolvedBorder;

    // Apply dimming for disabled or loading states
    final Color currentBg = effectivelyEnabled ? resolvedBg : resolvedBg.withValues(alpha: 0.5);
    final Color currentBorder = effectivelyEnabled ? resolvedBorder : resolvedBorder.withValues(alpha: 0.5);
    final Color currentTextColor = effectivelyEnabled 
        ? (outlined ? resolvedOutlinedText : resolvedOnBg)
        : (outlined ? resolvedOutlinedText : resolvedOnBg).withValues(alpha: 0.7);

    final TextStyle textStyle = context.appTextStyles.titleMedium.copyWith(
      color: currentTextColor,
    );

    // When outlined, render a native OutlinedButton for consistent fallback styling
    if (outlined) {
      return Skeleton.leaf(
        child: Align(
          alignment: alignment,
          child: SizedBox(
            height: kButtonHeight,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: currentBorder, width: 2),
                backgroundColor: AppPalette.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(buttonRadius),
                ),
                padding: EdgeInsets.zero,
                foregroundColor: resolvedOutlinedText,
              ),
              onPressed: isEnabled && !isLoading ? onPressed : null,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder:
                      (Widget? currentChild, List<Widget> previousChildren) =>
                          currentChild ?? const SizedBox.shrink(),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.98,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                  child: isLoading
                      ? DotsLoader(
                          key: const ValueKey<String>('loader'),
                          count: 5,
                          dotSize: 6,
                          gap: 5,
                          color: currentTextColor,
                          textColor: currentTextColor,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (icon != null) ...<Widget>[
                              IconTheme(
                                data: IconThemeData(
                                  color: textStyle.color,
                                  size: 20,
                                ),
                                child: icon!,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: AutoSizeText(
                                key: const ValueKey<String>('label'),
                                text,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle,
                                maxLines: 2,
                                softWrap: true,
                                minFontSize: 10,
                                wrapWords: false,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Skeleton.leaf(
      child: Align(
        alignment: alignment,
        child: AnimatedContainer(
          height: height ?? kButtonHeight,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: currentBg,
            borderRadius: BorderRadius.circular(buttonRadius),
            border: currentBorder == currentBg
                ? null
                : Border.all(color: currentBorder, width: 2),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(buttonRadius),
              onTap: isEnabled && !isLoading ? onPressed : null,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder:
                      (Widget? currentChild, List<Widget> previousChildren) =>
                          currentChild ?? const SizedBox.shrink(),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.98,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                  child: isLoading
                      ? DotsLoader(
                          key: const ValueKey<String>('loader'),
                          count: 5,
                          dotSize: 6,
                          gap: 5,
                          color: currentTextColor,
                          textColor: currentTextColor,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (icon != null) ...<Widget>[
                              IconTheme(
                                data: IconThemeData(
                                  color: textStyle.color,
                                  size: 20,
                                ),
                                child: icon!,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: AutoSizeText(
                                key: const ValueKey<String>('label'),
                                text,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle,
                                maxLines: 2,
                                softWrap: true,
                                minFontSize: 10,
                                wrapWords: false,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DotsLoader extends StatefulWidget {
  final int count;
  final double dotSize;
  final double gap;
  final Color color;
  final Color textColor;

  const DotsLoader({
    required this.textColor,
    super.key,
    this.count = 5,
    this.dotSize = 6,
    this.gap = 5,
    this.color = AppPalette.white,
  });

  @override
  State<DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<DotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (BuildContext context, Widget? _) {
      final double v = _controller.value;
      final List<Widget> children = <Widget>[];
      for (int i = 0; i < widget.count; i++) {
        final double phase = (v + i / widget.count) % 1.0;
        // Smooth 0..1 curve using cosine
        final double t = 0.5 - 0.5 * math.cos(phase * 2 * math.pi);
        final double scale = 0.6 + 0.4 * t;

        children.add(
          Transform.scale(
            scale: scale,
            child: Container(
              width: widget.dotSize,
              height: widget.dotSize,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );

        if (i != widget.count - 1) {
          children.add(SizedBox(width: widget.gap));
        }
      }

      return SizedBox(
        height: widget.dotSize * 2,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      );
    },
  );
}
