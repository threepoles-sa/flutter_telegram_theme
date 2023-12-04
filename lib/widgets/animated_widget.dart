import 'package:flutter/material.dart';

enum AnimationType { scale, rotate, fade, slide, width, height }

class CustomAnimatedWidget extends StatelessWidget {
  final Widget child;
  final AnimationController controller;
  final Animation<double> animation;
  final AnimationType animationType;

  const CustomAnimatedWidget({
    required this.child,
    required this.controller,
    required this.animation,
    required this.animationType,
    super.key,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) {
          switch (animationType) {
            case AnimationType.scale:
              return Transform.scale(
                scale: controller.value,
                child: child,
              );
            case AnimationType.rotate:
              return Transform.rotate(
                angle: controller.value * 2.0 * 3.14159, // 180 degrees
                child: child,
              );
            case AnimationType.fade:
              return Opacity(
                opacity: controller.value,
                child: child,
              );
            case AnimationType.slide:
              return Transform.translate(
                offset: Offset(controller.value * 100, 0),
                child: child,
              );
            case AnimationType.width:
              return SizedBox(
                width: animation.value,
                child: child,
              );
            case AnimationType.height:
              return SizedBox(
                height: animation.value,
                child: child,
              );
          }
        },
        child: child,
      );
}
