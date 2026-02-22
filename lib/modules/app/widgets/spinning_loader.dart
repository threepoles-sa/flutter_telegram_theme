import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Drop-in loading spinner matching your brand SVG.
/// Usage: const SpinningLoader()
class SpinningLoader extends StatefulWidget {
  /// Controls the rendered size (preserves 42:40 aspect ratio).
  final double size;

  const SpinningLoader({super.key, this.size = 42});

  @override
  State<SpinningLoader> createState() => _SpinningLoaderState();
}

class _SpinningLoaderState extends State<SpinningLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.size * (40 / 42);

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => Transform.rotate(
        angle: _controller.value * 2 * math.pi,
        child: child,
      ),
      child: CustomPaint(
        size: Size(widget.size, height),
        painter: _ThreeCirclesPainter(),
      ),
    );
  }
}

class _ThreeCirclesPainter extends CustomPainter {
  // Original SVG viewBox: 42 × 40
  static const _vbW = 42.0;
  static const _vbH = 40.0;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _vbW;
    final sy = size.height / _vbH;

    // ── Circle 1 ── cx=7  cy=20  r=4  #A5A5A5
    canvas.drawCircle(
      Offset(7 * sx, 20 * sy),
      4 * sx,
      Paint()..color = const Color(0xFFA5A5A5),
    );

    // ── Circle 2 ── cx=21 cy=20  r=4  #67B8AC @ 58 % opacity
    canvas.drawCircle(
      Offset(21 * sx, 20 * sy),
      4 * sx,
      Paint()..color = const Color(0xFF67B8AC).withValues(alpha: 0.58),
    );

    // ── Circle 3 ── cx=35 cy=20  r=4  #006C35
    canvas.drawCircle(
      Offset(35 * sx, 20 * sy),
      4 * sx,
      Paint()..color = const Color(0xFF006C35),
    );
  }

  // Circles are static relative to each other — no repaint needed.
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
