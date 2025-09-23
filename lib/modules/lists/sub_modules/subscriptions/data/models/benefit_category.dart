import 'package:flutter/material.dart';

class BenefitCategory {
  final String title;
  final List<String> benefits;
  final MaterialColor color; // Directly usable in UI
  final IconData icon; // Directly usable in UI

  const BenefitCategory({
    required this.title,
    required this.benefits,
    required this.color,
    required this.icon,
  });

  factory BenefitCategory.fromMap(String title, Map<String, dynamic> json) {
    final List<dynamic> rawBenefits =
        (json['benefits'] as List<dynamic>? ?? <dynamic>[]);
    final String hex = (json['color'] as String?)?.trim() ?? '3366FF';
    final String iconName = (json['icon'] as String?)?.trim() ?? 'default_icon';
    return BenefitCategory(
      title: title,
      benefits: rawBenefits.whereType<String>().toList(),
      color: _materialColorFromHex(hex) ?? Colors.blue,
      icon: _iconFromName(iconName),
    );
  }
}

MaterialColor? _materialColorFromHex(String hex) {
  String value = hex.replaceAll('#', '').toUpperCase();
  if (value.length == 6) {
    value = 'FF$value'; // add full alpha by default
  }
  if (value.length != 8) return null;
  try {
    final Color base = Color(int.parse(value, radix: 16));
    // Build a simple swatch around the base color.
    Map<int, Color> swatch = <int, Color>{
      50: base.withValues(alpha: 0.1),
      100: base.withValues(alpha: 0.2),
      200: base.withValues(alpha: 0.3),
      300: base.withValues(alpha: 0.4),
      400: base.withValues(alpha: 0.5),
      500: base, // main
      600: _shade(base, -0.05),
      700: _shade(base, -0.1),
      800: _shade(base, -0.15),
      900: _shade(base, -0.2),
    };
    return MaterialColor(base.value, swatch);
  } catch (_) {
    return null;
  }
}

Color _shade(Color c, double amount) {
  final HSLColor hsl = HSLColor.fromColor(c);
  final double l = (hsl.lightness + amount).clamp(0.0, 1.0);
  return hsl.withLightness(l).toColor();
}

IconData _iconFromName(String name) {
  switch (name) {
    case 'management_icon':
      return Icons.manage_accounts_rounded;
    case 'payments_icon':
      return Icons.payments_rounded;
    case 'reports_icon':
      return Icons.insights_rounded;
    case 'settings_icon':
      return Icons.settings_rounded;
    default:
      return Icons.star_rounded;
  }
}
