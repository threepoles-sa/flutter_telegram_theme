import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

class AnimatedLikeButton extends StatefulWidget {
  final bool initiallyLiked;
  final ValueChanged<bool>? onChanged;
  final int votesCount;

  const AnimatedLikeButton({
    super.key,
    this.initiallyLiked = false,
    this.onChanged,
    this.votesCount = 0,
  });

  @override
  State<AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<AnimatedLikeButton>
    with SingleTickerProviderStateMixin {
  bool _liked = false;
  double _scale = 1.0;
  late AnimationController _fireworksController;
  final List<_Particle> _particles = <_Particle>[];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _liked = widget.initiallyLiked;
    _fireworksController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 600),
        )..addListener(() {
          setState(() {
            for (_Particle particle in _particles) {
              particle.update();
            }
          });
        });
  }

  @override
  void didUpdateWidget(AnimatedLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync internal state when the initiallyLiked parameter changes
    if (oldWidget.initiallyLiked != widget.initiallyLiked) {
      setState(() {
        _liked = widget.initiallyLiked;
      });
    }
  }

  @override
  void dispose() {
    _fireworksController.dispose();
    super.dispose();
  }

  void _onPressed() {
    HapticFeedback.lightImpact();

    setState(() {
      _liked = !_liked;
      _scale = 1.3;
    });

    // Trigger fireworks only when liking
    if (_liked) {
      _triggerFireworks();
    }

    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _scale = 1.0);
      }
    });

    widget.onChanged?.call(_liked);
  }

  void _triggerFireworks() {
    _particles.clear();

    // Create 12 particles in a circular pattern
    for (int i = 0; i < 12; i++) {
      final double angle = (i / 12) * 2 * pi;
      final double velocity = 50.0 + _random.nextDouble() * 30.0;

      _particles.add(
        _Particle(
          angle: angle,
          velocity: velocity,
          color: _getRandomColor(context),
          size: 4.0 + _random.nextDouble() * 3.0,
        ),
      );
    }

    _fireworksController.forward(from: 0.0);
  }

  Color _getRandomColor(BuildContext context) {
    final List<Color> colors = <Color>[
      context.appColors.primary,
      context.appColors.warning,
      context.appColors.timelineStatusBackground,
      context.appColors.error,
      context.appColors.statusInProgress,
      context.appColors.info,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;
    final Brightness brightness = Theme.of(context).brightness;
    final Color inactiveIconColor = brightness == Brightness.dark
        ? appColors.onSurfaceSecondary
        : appColors.disabledBackground;

    return SizedBox(
      height: 50,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: <Widget>[
          // Fireworks particles
          if (_particles.isNotEmpty)
            CustomPaint(
              painter: _FireworksPainter(
                particles: _particles,
                progress: _fireworksController.value,
              ),
            ),
          // Like button
          AnimatedScale(
            scale: _scale,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: InkWell(
              onTap: _onPressed,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: appColors.infoCardHeader,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: appColors.primary),
                ),
                child: Row(
                  spacing: 8,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      _liked ? Icons.thumb_up : Icons.thumb_up_off_alt,
                      color: _liked ? appColors.primary : inactiveIconColor,
                      size: 20,
                    ),
                    Text(
                      '${widget.votesCount}',
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: appColors.onSurface,
                          ) ??
                          context.appTextStyles.bodySmall.copyWith(
                            color: appColors.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double velocity;
  final Color color;
  final double size;
  double x = 0;
  double y = 0;
  double opacity = 1.0;

  _Particle({
    required this.angle,
    required this.velocity,
    required this.color,
    required this.size,
  });

  void update() {
    x = cos(angle) * velocity;
    y = sin(angle) * velocity;
    opacity = max(0.0, 1.0 - (velocity / 80.0));
  }
}

class _FireworksPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _FireworksPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);

    for (_Particle particle in particles) {
      final Paint paint = Paint()
        ..color = particle.color.withValues(
          alpha: particle.opacity * (1 - progress),
        )
        ..style = PaintingStyle.fill;

      final Offset position =
          center + Offset(particle.x * progress, particle.y * progress);

      canvas.drawCircle(position, particle.size * (1 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_FireworksPainter oldDelegate) => true;
}
