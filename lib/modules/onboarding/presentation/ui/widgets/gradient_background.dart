import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class GradientBackground extends StatefulWidget {
  final int shakeToken;

  const GradientBackground({super.key, this.shakeToken = 0});

  @override
  State<GradientBackground> createState() => _GradientBackgroundState();
}

class _GradientBackgroundState extends State<GradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(GradientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeToken != oldWidget.shakeToken) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return SizedBox.expand(
      child: Container(
        color: kOnBoardingPrimaryColor,
        child: AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (BuildContext context, Widget? child) => RepaintBoundary(
            child: CustomPaint(
              painter: _GradientPainter(
                size: size,
                shakeProgress: _shakeAnimation.value,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientPainter extends CustomPainter {
  final Size size;
  final double shakeProgress;

  _GradientPainter({required this.size, required this.shakeProgress});

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate shake offset with large movements for visibility
    final double maxOffset = size.width * 0.15; // 15% of screen width

    // Green gradient moves in a circular pattern
    final double greenShakeX =
        math.sin(shakeProgress * math.pi * 2) * maxOffset * (1 - shakeProgress);
    final double greenShakeY =
        math.cos(shakeProgress * math.pi * 2) * maxOffset * (1 - shakeProgress);

    // Blue gradient moves in opposite circular pattern
    final double blueShakeX =
        math.sin(shakeProgress * math.pi * 2 + math.pi) *
        maxOffset *
        (1 - shakeProgress);
    final double blueShakeY =
        math.cos(shakeProgress * math.pi * 2 + math.pi) *
        maxOffset *
        (1 - shakeProgress);

    // Green gradient with shake offset
    final Offset greenCenter = Offset(
      size.width * 0.5 + greenShakeX,
      greenShakeY,
    );

    final Paint greenPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          Colors.green.shade600.withOpacity(0.4),
          Colors.green.shade500.withOpacity(0.25),
          Colors.green.shade400.withOpacity(0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: greenCenter, radius: 300))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    canvas.drawCircle(greenCenter, 300, greenPaint);

    // Blue gradient with shake offset
    final Offset blueCenter = Offset(
      size.width * 0.5 + blueShakeX,
      size.height + blueShakeY,
    );

    final Paint bluePaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          Colors.blue.shade600.withOpacity(0.4),
          Colors.blue.shade500.withOpacity(0.25),
          Colors.blue.shade400.withOpacity(0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: blueCenter, radius: 300))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    canvas.drawCircle(blueCenter, 300, bluePaint);
  }

  @override
  bool shouldRepaint(_GradientPainter oldDelegate) =>
      oldDelegate.shakeProgress != shakeProgress;
}
