import 'package:flutter/material.dart';

/// Raw color palette constants.
///
/// These are the base color values used throughout the app.
/// For theme-aware colors, use `AppColors` extension instead.
///
/// Usage:
/// - Use these constants directly for hardcoded colors that don't change with theme
/// - Import: `import 'package:customer/core/theme/app_palette.dart';`
abstract class AppPalette {
  // ===== Primary Brand Colors =====
  /// Primary brand color (#6E8381)
  static const Color primary = Color(0xFF6E8381);

  /// Primary light variant (#D9EAEB) - interactive elements, badges
  static const Color primaryLight = Color(0xFFD9EAEB);

  /// Primary lighter variant (#F2F6F6) - subtle card backgrounds
  static const Color primaryLighter = Color(0xFFF2F6F6);

  /// Primary dark variant (#3D4847) - borders, dark accents
  static const Color primaryDark = Color(0xFF3D4847);

  // ===== Neutrals - Black & White =====
  /// Pure white (#FFFFFF)
  static const Color white = Color(0xFFFFFFFF);

  /// Pure black (#000000)
  static const Color black = Color(0xFF000000);

  /// Black with 54% opacity (secondary text/icons)
  static const Color black54 = Color(0x8A000000);

  /// Black with 5% opacity (subtle shadows)
  static const Color black05 = Color(0x0D000000);

  /// Transparent color
  static const Color transparent = Color(0x00000000);

  // ===== Gray Scale =====
  /// Off-white / Light gray (#EEEEEE) - outlines
  static const Color gray100 = Color(0xFFEEEEEE);

  /// Medium light gray (#E0E0E0) - shimmer, dividers
  static const Color gray200 = Color(0xFFE0E0E0);

  /// Medium gray (#BDBDBD) - disabled state
  static const Color gray400 = Color(0xFFBDBDBD);

  /// Standard gray (#9E9E9E) - unselected, placeholder
  static const Color gray500 = Color(0xFF9E9E9E);

  // ===== Status Colors =====
  /// Error/danger red (#F44336) - Material red
  static const Color error = Color(0xFFF44336);

  /// Error red shade 400 (#EF5350)
  static const Color red400 = Color(0xFFEF5350);

  /// Dark red shade 700 (#D32F2F) - for dark mode contrast
  static const Color red700 = Color(0xFFD32F2F);

  /// Error red bright (#FF3D35)
  static const Color red = Color(0xFFFF3D35);

  /// Success green (#59AC77)
  static const Color green = Color(0xFF59AC77);

  /// Rating star color - amber (#FFC107)
  static const Color starColor = Color(0xFFFFC107);

  /// Rating yellow (#FEBF21)
  static const Color yellow = Color(0xFFFEBF21);

  // ===== Dark Theme Palette =====
  /// Dark theme base surface (#121212)
  static const Color darkSurface = Color(0xFF121212);

  /// Dark theme card/elevated surface (#1E1E1E)
  static const Color darkCard = Color(0xFF1E1E1E);

  /// Dark theme background (#121212)
  static const Color darkBackground = Color(0xFF121212);

  /// Dark theme sheet background (#272B2B)
  static const Color darkSheet = Color(0xFF272B2B);

  /// Dark theme outline/border (#3D3D3D)
  static const Color darkOutline = Color(0xFF3D3D3D);

  /// Dark theme primary text (#E0E0E0)
  static const Color darkTextPrimary = Color(0xFFE0E0E0);

  /// Dark theme secondary text (#A0A0A0)
  static const Color darkTextSecondary = Color(0xFFA0A0A0);

  // ===== Legacy Colors (from k-prefixed constants) =====
  // These maintain backward compatibility during migration

  /// Legacy primary (#AFD3CE) - light green
  static const Color legacyPrimary = Color(0xFFAFD3CE);

  /// Legacy primary dark (rgb 89,160,150)
  static const Color legacyPrimaryDark = Color.fromARGB(255, 89, 160, 150);

  /// Legacy primary 200 (#DEEDEB)
  static const Color legacyPrimary200 = Color(0xFFDEEDEB);

  /// Secondary gray (#A5A5A5)
  static const Color secondary = Color(0xFFA5A5A5);

  /// Medium text color (#7E7E7E) - legacy kBlackColor800
  static const Color textMedium = Color(0xFF7E7E7E);

  /// Light border (#CDCDCD) - legacy kBlackColor750
  static const Color borderLight = Color(0xFFCDCDCD);

  /// Divider color (#E6E6E6) - legacy kBlackColor600
  static const Color divider = Color(0xFFE6E6E6);
}
