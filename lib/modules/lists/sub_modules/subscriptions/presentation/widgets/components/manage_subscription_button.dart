import 'package:flutter/material.dart';

class ManageSubscriptionButton extends StatelessWidget {
  const ManageSubscriptionButton({
    required this.label,
    super.key,
    this.onPressed,
    this.enabled = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ElevatedButton(
          onPressed: enabled && !isLoading ? onPressed : null,
          child: isLoading ? const CircularProgressIndicator() : Text(label),
        ),
      );
}
