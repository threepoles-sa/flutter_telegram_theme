import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_strings.dart';

class BenefitCategory {
  final String title;
  final List<String> benefits;
  final MaterialColor color; // Directly usable in UI
  final IconData icon; // Directly usable in UI (fallback)
  final String? assetIcon; // Optional SVG asset path

  const BenefitCategory({
    required this.title,
    required this.benefits,
    required this.color,
    required this.icon,
    this.assetIcon,
  });

  factory BenefitCategory.fromMap(String title, Map<String, dynamic> json) {
    final List<dynamic> rawBenefits =
        (json['benefits'] as List<dynamic>? ?? <dynamic>[]);
    final String hex = (json['color'] as String?)?.trim() ?? '3366FF';
    final String iconName = (json['icon'] as String?)?.trim() ?? 'default_icon';
    final String? asset = _assetFromName(iconName);

    return BenefitCategory(
      title: title,
      benefits: rawBenefits.whereType<String>().toList(),
      color: _materialColorFromHex(hex) ?? Colors.blue,
      icon: _iconFromName(iconName),
      assetIcon: asset,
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
    // Legacy/service keys
    case 'management_icon':
      return Icons.manage_accounts_rounded;
    case 'payments_icon':
      return Icons.payments_rounded;
    case 'reports_icon':
      return Icons.insights_rounded;
    case 'settings_icon':
      return Icons.settings_rounded;

    // Flutter IconData names used in JSON (outlined variants)
    case 'admin_panel_settings_outlined':
      return Icons.admin_panel_settings_outlined;
    case 'payments_outlined':
      return Icons.payments_outlined;
    case 'insert_chart_outlined':
      return Icons.insert_chart_outlined;
    case 'settings_outlined':
      return Icons.settings_outlined;

    default:
      // Fallback icon so UI still renders when mapping is missing
      return Icons.star_rounded;
  }
}

/// Optionally map icon JSON names to asset SVGs (when available in `AppStrings`).
String? _assetFromName(String name) {
  switch (name) {
    case 'ri_admin-line':
    case 'admin_panel_settings_outlined':
      return AppStrings.adminLineIcon;
    case 'hugeicons_payment-02':
    case 'payments_outlined':
      return AppStrings.paymentHugeIcon;
    case 'lsicon_report-outline':
    case 'insert_chart_outlined':
      return AppStrings.reportOutlineIcon;
    case 'lsicon_setting-outline':
    case 'settings_outlined':
      return AppStrings.settingOutlineIcon;
    default:
      return null;
  }
}
