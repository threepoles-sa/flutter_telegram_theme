import 'dart:ui';

import 'package:flutter/material.dart';

class CustomRectTween extends RectTween {
  /// {@macro custom_rect_tween}
  CustomRectTween({
    super.begin,
    super.end,
  });

  @override
  Rect lerp(double t) {
    final double elasticCurveValue = Curves.easeOut.transform(t);
    return Rect.fromLTRB(
      lerpDouble(begin?.left, end?.left, elasticCurveValue)!,
      lerpDouble(begin?.top, end?.top, elasticCurveValue)!,
      lerpDouble(begin?.right, end?.right, elasticCurveValue)!,
      lerpDouble(begin?.bottom, end?.bottom, elasticCurveValue)!,
    );
  }
}

class ConstrainedView extends StatelessWidget {
  final Widget child;
  final double width;

  const ConstrainedView({
    required this.child,
    required this.width,
    super.key,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) =>
            constraints.maxWidth < width ? const Text('') : child,
      );
}
