import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AnimatedLikeButton extends StatefulWidget {
  final bool initiallyLiked;
  final ValueChanged<bool>? onChanged;

  const AnimatedLikeButton({
    super.key,
    this.initiallyLiked = false,
    this.onChanged,
  });

  @override
  State<AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<AnimatedLikeButton> {
  bool _liked = false;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _liked = widget.initiallyLiked;
  }

  void _onPressed() {
    HapticFeedback.lightImpact(); // ✅ Haptic feedback

    setState(() {
      _liked = !_liked;
      _scale = 1.3; // pulse up
    });

    // Return to normal scale after short delay
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _scale = 1.0);
      }
    });

    widget.onChanged?.call(_liked);
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _scale,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
    child: IconButton(
      iconSize: 30,
      onPressed: _onPressed,
      icon: Icon(
        _liked ? Icons.favorite : Icons.favorite_border,
        color: _liked ? Colors.redAccent : Colors.grey,
      ),
      tooltip: _liked ? 'Liked' : 'Like',
    ),
  );
}
