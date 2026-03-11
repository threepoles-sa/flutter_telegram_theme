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
  late AnimationController _fadeController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _opacityAnimation =
        TweenSequence<double>(<TweenSequenceItem<double>>[
          TweenSequenceItem<double>(
            tween: Tween<double>(
              begin: 1.0,
              end: 0.25,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
            weight: 50,
          ),
          TweenSequenceItem<double>(
            tween: Tween<double>(
              begin: 0.25,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeInCubic)),
            weight: 50,
          ),
        ]).animate(
          CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
        );
  }

  @override
  void didUpdateWidget(GradientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeToken != oldWidget.shakeToken) {
      _fadeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Container(
      color: kOnBoardingPrimaryColor,
      child: AnimatedBuilder(
        animation: _opacityAnimation,
        builder: (BuildContext context, Widget? child) => RepaintBoundary(
          child: CustomPaint(
            painter: _GradientPainter(opacityFactor: _opacityAnimation.value),
          ),
        ),
      ),
    ),
  );
}

class _GradientPainter extends CustomPainter {
  final double opacityFactor;

  _GradientPainter({required this.opacityFactor});

  @override
  void paint(Canvas canvas, Size size) {
    final double clampedOpacity = opacityFactor.clamp(0.0, 1.0);

    final Offset greenCenter = Offset(size.width * 0.5, 0);

    final Paint greenPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          Colors.green.shade600.withOpacity(0.4 * clampedOpacity),
          Colors.green.shade500.withOpacity(0.25 * clampedOpacity),
          Colors.green.shade400.withOpacity(0.1 * clampedOpacity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: greenCenter, radius: 300))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    canvas.drawCircle(greenCenter, 300, greenPaint);

    final Offset blueCenter = Offset(size.width * 0.5, size.height);

    final Paint bluePaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          Colors.blue.shade600.withOpacity(0.4 * clampedOpacity),
          Colors.blue.shade500.withOpacity(0.25 * clampedOpacity),
          Colors.blue.shade400.withOpacity(0.1 * clampedOpacity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: blueCenter, radius: 300))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    canvas.drawCircle(blueCenter, 300, bluePaint);
  }

  @override
  bool shouldRepaint(_GradientPainter oldDelegate) =>
      oldDelegate.opacityFactor != opacityFactor;
}
