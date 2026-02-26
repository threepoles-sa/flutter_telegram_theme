import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

import 'package:flutter/services.dart';

class GradientBackground extends StatelessWidget {
  final Color color;
  final Widget? child;

  const GradientBackground({required this.color, super.key, this.child});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = Theme.of(context).extension<AppColors>()!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).appBarTheme.systemOverlayStyle ??
          SystemUiOverlayStyle.dark,
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: <Color>[
              color,
              colors.surface,
            ],
            stops: const <double>[0.0, 0.3],
            center: const Alignment(0, -1),
            radius: 1.2,
          ),
        ),
        child: child,
      ),
    );
  }
}
