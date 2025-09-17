import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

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
    this.bgColor = kLightGreenColor,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle = context.textTheme.titleMedium!.copyWith(
      color: kWhiteColor,
      fontWeight: FontWeight.w500,
    );

    return Align(
      alignment: alignment,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double available = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width;
          final double fullWidth = math.min(available, maxWidth);

          const int dotsCount = 5;
          const double dotSize = 6;
          const double gap = 5;
          final bool canTap = isEnabled && !isLoading;

          return AnimatedContainer(
            width: fullWidth,
            height: kButtonHeight,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(buttonRadius),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(buttonRadius),
                onTap: canTap ? onPressed : null,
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
                        ? const _DotsLoader(
                            key: ValueKey('loader'),
                            count: dotsCount,
                            dotSize: dotSize,
                            gap: gap,
                          )
                        : Text(
                            key: const ValueKey('label'),
                            text,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: textStyle,
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DotsLoader extends StatefulWidget {
  final int count;
  final double dotSize;
  final double gap;

  const _DotsLoader({
    super.key,
    this.count = 5,
    this.dotSize = 6,
    this.gap = 5,
  });

  @override
  State<_DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<_DotsLoader>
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
              decoration: const BoxDecoration(
                color: kWhiteColor,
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
