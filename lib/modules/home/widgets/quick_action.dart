import 'dart:math' as math;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class QuickAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const QuickAction({
    required this.title,
    required this.icon,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 70,
        height: 90,
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer.withOpacity(0.2),
          borderRadius: BorderRadius.circular(6),
          border: Border(
            bottom: BorderSide(
              color: scheme.tertiary,
              width: 4.0, // Calculated from SVG path coordinates (Y=66 to Y=70)
            ),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Main Content: Icon and Text centered
            Positioned(
              left: 4,
              right: 4,
              top: 8,
              bottom: 8,
              child: Column(
                spacing: 6,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: scheme.tertiaryContainer.withOpacity(0.24),
                      border: Border.all(
                        color: scheme.tertiary.withOpacity(0.53),
                        width: 1,
                      ),
                    ),
                    child: Icon(icon, size: 14, color: scheme.tertiary),
                  ),

                  AutoSizeText(
                    title,
                    style:
                        theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 19 / 13,
                          color: scheme.onSurface,
                        ) ??
                        const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 19 / 13,
                          color: Color(0xFF252525),
                        ),
                    textAlign: TextAlign.center,
                    minFontSize: 10,
                    softWrap: false,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Top Left Badge (Group 70909 / Ellipse 426)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                transform: Matrix4.rotationZ(
                  (context.isRtl ? 1 : -1) * math.pi / 4,
                ),
                transformAlignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer.withOpacity(0.36),
                  border: Border.all(
                    color: const Color.fromRGBO(0, 0, 0, 0.07),
                    width: 1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  size: 7,
                  color: scheme.tertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
