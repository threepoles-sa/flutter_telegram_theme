import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class GradientBackground extends StatelessWidget {
  final Color color;
  final Widget? child;

  const GradientBackground({required this.color, super.key, this.child});

  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: <Color>[
            color,
            kWhiteColor,
          ],
          stops: const <double>[0.0, 0.3],
          center: const Alignment(0, -1),
          radius: 1.2,
        ),
      ),
      child: child,
    );
  }
