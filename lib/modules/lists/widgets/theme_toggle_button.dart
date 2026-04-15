import 'package:circular_theme_reveal/circular_theme_reveal.dart';
import 'package:flutter/material.dart';

class ThemeToggleButton extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggle;

  const ThemeToggleButton({
    required this.isDarkMode,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
    onPressed: () async {
      final bool newValue = !isDarkMode;

      // Get button center position for the reveal origin
      final Offset center = CircularThemeRevealOverlay.getCenterFromContext(
        context,
      );
      final CircularThemeRevealOverlayState? overlay =
          CircularThemeRevealOverlay.of(context);

      if (overlay != null) {
        // Start circular reveal animation
        await overlay.startTransition(
          center: center,
          reverse: false, // ensures it always expands from the click point
          onThemeChange: () => onToggle(newValue),
        );
      } else {
        // Fallback if overlay not found
        onToggle(newValue);
      }
    },
  );
}
