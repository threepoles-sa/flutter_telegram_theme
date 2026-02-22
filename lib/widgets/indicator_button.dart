import 'dart:math' as math;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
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
  final Color bgColor;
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
    this.bgColor = kBlackColor,
    this.outlined = false,
    this.borderColor,
    this.icon,
    this.textColor = kWhiteColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveTextColor =
        textColor ??
        (outlined
            ? (borderColor ?? kWhiteColor)
            : ((bgColor.computeLuminance() > 0.5) ? kBlackColor : kWhiteColor));

    final TextStyle textStyle = context.textTheme.titleMedium!.copyWith(
      color: effectiveTextColor,
      fontWeight: FontWeight.w500,
    );

    return Skeleton.leaf(
      child: Align(
        alignment: alignment,
        child: AnimatedContainer(
          height: height ?? kButtonHeight,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: outlined
                ? Colors.transparent
                : (isEnabled ? bgColor : bgColor.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(buttonRadius),
            border: outlined
                ? Border.all(
                    color: (isEnabled
                        ? (borderColor ?? effectiveTextColor)
                        : (borderColor ?? effectiveTextColor).withValues(alpha: 0.6)),
                    width: 2,
                  )
                : null,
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
                          color: effectiveTextColor,
                          textColor: effectiveTextColor,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (icon != null) ...<Widget>[
                              icon!,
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
    this.color = kWhiteColor,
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
