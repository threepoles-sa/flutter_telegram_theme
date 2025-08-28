import 'package:flutter/material.dart';

class PlanSubscribeButton extends StatelessWidget {
  const PlanSubscribeButton({
    required this.label,
    super.key,
    this.onPressed,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          child: Text(label),
        ),
      );
}
