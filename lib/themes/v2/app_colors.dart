import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_palette.dart';

/// Semantic color system for light/dark mode support.
///
/// This extension provides theme-aware colors that automatically adapt
/// based on the current theme mode (light/dark).
///
/// Usage:
/// ```dart
/// final colors = context.appColors;
/// Container(color: colors.surface);
/// Text('Hello', style: TextStyle(color: colors.onSurface));
/// ```
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    // Brand colors
    required this.primary,
    required this.selectedIndicatorColor,
    required this.unselectedIndicatorColor,
    required this.onPrimary,
    required this.tertiary,
    required this.onTertiary,
    // Surface colors
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerLowest,
    // Text/Icon colors
    required this.onSurface,
    required this.onSurfaceSecondary,
    required this.onSurfaceTertiary,
    required this.onSurfaceDisabled,
    // Border/Outline colors
    required this.outline,
    required this.outlineVariant,
    // Selection states
    required this.selectedBackground,
    required this.onSelected,
    required this.disabledBackground,
    // Selected card (flips bg on selection) - for smooth theme transitions
    required this.selectedCardBackground,
    required this.onSelectedCard,
    // Special
    required this.shadow,
    // Status
    required this.error,
    required this.onError,
    // Semantic Refinement
    required this.secondary,
    required this.secondaryContainer,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.inverseOnSurface,
    // Reservation timeline
    required this.timelineGridDivider,
    required this.timelineGroupBorder,
    required this.timelineNowIndicator,
    required this.warning,
    
    // Status - Success
    required this.success,
    required this.onSuccess,
  });

  // ===== Brand Colors =====
  /// Primary brand color
  final Color primary;

  /// Color for selected indicators
  final Color selectedIndicatorColor;

  /// Color for unselected indicators
  final Color unselectedIndicatorColor;

  /// Text/icon color on primary background
  final Color onPrimary;

  /// Tertiary color (brand teal)
  final Color tertiary;

  /// Text/icon color on tertiary background
  final Color onTertiary;

  // ===== Surface Colors =====
  /// Main surface color (scaffold, cards, sheets)
  final Color surface;

  /// Container surface (input fields, empty states)
  final Color surfaceContainer;

  /// Higher emphasis container surface
  final Color surfaceContainerHigh;

  /// Lowest elevation surface (Pure white in light mode, transparent in dark mode)
  final Color surfaceContainerLowest;

  // ===== Text/Icon Colors =====
  /// Primary text and icon color
  final Color onSurface;

  /// Secondary text color (subtitles, less emphasis)
  final Color onSurfaceSecondary;

  /// Tertiary text color (hints, labels, disabled icons)
  final Color onSurfaceTertiary;

  /// Disabled text/icon color
  final Color onSurfaceDisabled;

  // ===== Border/Outline Colors =====
  /// Standard border/outline color
  final Color outline;

  /// Lighter outline variant (unselected states)
  final Color outlineVariant;

  // ===== Selection States =====
  /// Background color for selected items (cards, buttons)
  final Color selectedBackground;

  /// Text/icon color on selected background
  final Color onSelected;

  /// Background for disabled elements
  final Color disabledBackground;

  // ===== Selected Card (for cards that flip bg on selection) =====
  /// Background for selected cards (black in light mode, white in dark mode)
  /// Used for cards that need smooth theme transitions when selected
  final Color selectedCardBackground;

  /// Text/icon color on selected card background
  final Color onSelectedCard;

  // ===== Special Colors =====
  /// Shadow color
  final Color shadow;

  // ===== Status Colors =====
  /// Error/destructive color
  final Color error;

  /// Text/icon color on error background
  final Color onError;

  // ===== Semantic Colors =====
  /// Secondary brand color
  final Color secondary;

  /// Secondary container color
  final Color secondaryContainer;

  /// Primary container color
  final Color primaryContainer;

  /// Text color on primary container
  final Color onPrimaryContainer;

  /// Inverse on surface color (for light text on brand/dark backgrounds)
  final Color inverseOnSurface;

  // ===== Reservation Timeline =====
  /// Faint vertical grid divider in 3-day timeline
  final Color timelineGridDivider;

  /// Border color for grouped reservation blocks
  final Color timelineGroupBorder;

  /// Current-time indicator line color
  final Color timelineNowIndicator;

  /// Warning/retry color (orange)
  final Color warning;

  // ===== Status - Success =====
  /// Success/confirmed status color
  final Color success;

  /// Text/icon color on success background
  final Color onSuccess;

  @override
  AppColors copyWith({
    Color? primary,
    Color? selectedIndicatorColor,
    Color? unselectedIndicatorColor,
    Color? surface,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? onSurface,
    Color? onSurfaceSecondary,
    Color? onSurfaceTertiary,
    Color? onSurfaceDisabled,
    Color? outline,
    Color? outlineVariant,
    Color? selectedBackground,
    Color? onSelected,
    Color? disabledBackground,
    Color? selectedCardBackground,
    Color? onSelectedCard,
    Color? onPrimary,
    Color? tertiary,
    Color? onTertiary,
    Color? shadow,
    Color? error,
    Color? onError,
    Color? secondary,
    Color? secondaryContainer,
    Color? inverseOnSurface,
    Color? surfaceContainerLowest,
    Color? timelineGridDivider,
    Color? timelineGroupBorder,
    Color? timelineNowIndicator,
    Color? warning,
    Color? success,
    Color? onSuccess,
  }) => AppColors(
    primary: primary ?? this.primary,
    selectedIndicatorColor:
        selectedIndicatorColor ?? this.selectedIndicatorColor,
    unselectedIndicatorColor:
        unselectedIndicatorColor ?? this.unselectedIndicatorColor,
    onPrimary: onPrimary ?? this.onPrimary,
    tertiary: tertiary ?? this.tertiary,
    onTertiary: onTertiary ?? this.onTertiary,
    surface: surface ?? this.surface,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    surfaceContainerLowest:
        surfaceContainerLowest ?? this.surfaceContainerLowest,
    onSurface: onSurface ?? this.onSurface,
    onSurfaceSecondary: onSurfaceSecondary ?? this.onSurfaceSecondary,
    onSurfaceTertiary: onSurfaceTertiary ?? this.onSurfaceTertiary,
    onSurfaceDisabled: onSurfaceDisabled ?? this.onSurfaceDisabled,
    outline: outline ?? this.outline,
    outlineVariant: outlineVariant ?? this.outlineVariant,
    selectedBackground: selectedBackground ?? this.selectedBackground,
    onSelected: onSelected ?? this.onSelected,
    disabledBackground: disabledBackground ?? this.disabledBackground,
    selectedCardBackground:
        selectedCardBackground ?? this.selectedCardBackground,
    onSelectedCard: onSelectedCard ?? this.onSelectedCard,
    shadow: shadow ?? this.shadow,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    secondary: secondary ?? this.secondary,
    secondaryContainer: secondaryContainer ?? this.secondaryContainer,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    inverseOnSurface: inverseOnSurface ?? this.inverseOnSurface,
    timelineGridDivider: timelineGridDivider ?? this.timelineGridDivider,
    timelineGroupBorder: timelineGroupBorder ?? this.timelineGroupBorder,
    timelineNowIndicator: timelineNowIndicator ?? this.timelineNowIndicator,
    warning: warning ?? this.warning,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      selectedIndicatorColor: Color.lerp(
        selectedIndicatorColor,
        other.selectedIndicatorColor,
        t,
      )!,
      unselectedIndicatorColor: Color.lerp(
        unselectedIndicatorColor,
        other.unselectedIndicatorColor,
        t,
      )!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      onTertiary: Color.lerp(onTertiary, other.onTertiary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      surfaceContainerLowest: Color.lerp(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
        t,
      )!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceSecondary: Color.lerp(
        onSurfaceSecondary,
        other.onSurfaceSecondary,
        t,
      )!,
      onSurfaceTertiary: Color.lerp(
        onSurfaceTertiary,
        other.onSurfaceTertiary,
        t,
      )!,
      onSurfaceDisabled: Color.lerp(
        onSurfaceDisabled,
        other.onSurfaceDisabled,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      selectedBackground: Color.lerp(
        selectedBackground,
        other.selectedBackground,
        t,
      )!,
      onSelected: Color.lerp(onSelected, other.onSelected, t)!,
      disabledBackground: Color.lerp(
        disabledBackground,
        other.disabledBackground,
        t,
      )!,
      selectedCardBackground: Color.lerp(
        selectedCardBackground,
        other.selectedCardBackground,
        t,
      )!,
      onSelectedCard: Color.lerp(onSelectedCard, other.onSelectedCard, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryContainer: Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer: Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      inverseOnSurface: Color.lerp(inverseOnSurface, other.inverseOnSurface, t)!,
      timelineGridDivider: Color.lerp(timelineGridDivider, other.timelineGridDivider, t)!,
      timelineGroupBorder: Color.lerp(timelineGroupBorder, other.timelineGroupBorder, t)!,
      timelineNowIndicator: Color.lerp(timelineNowIndicator, other.timelineNowIndicator, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
    );
  }

  // ===== LIGHT THEME =====
  static const AppColors light = AppColors(
    // Brand
    primary: AppPalette.legacyPrimary,
    selectedIndicatorColor: AppPalette.primaryDark,
    unselectedIndicatorColor: AppPalette.gray500,
    onPrimary: AppPalette.white,
    tertiary: Color(0xFF67B8AC),
    onTertiary: Color(0xFFD9EAE7),
    // Surfaces
    surface: AppPalette.white,
    surfaceContainer: Color(0xFFFAFAFA), // Grey.shade50
    surfaceContainerHigh: Color(0xFFF5F5F5), // Grey.shade100
    surfaceContainerLowest: AppPalette.white,
    // Text/Icons
    onSurface: AppPalette.black,
    onSurfaceSecondary: Color(0xFF565656),
    onSurfaceTertiary: AppPalette.textMedium,
    onSurfaceDisabled: AppPalette.gray400,
    // Borders/Outlines
    outline: AppPalette.gray100,
    outlineVariant: AppPalette.divider,
    // Selection
    selectedBackground: AppPalette.black,
    onSelected: AppPalette.white,
    disabledBackground: Color(0xFFD9D9D9),
    // Selected card (flips bg)
    selectedCardBackground: AppPalette.black,
    onSelectedCard: AppPalette.white,
    // Special
    shadow: AppPalette.black05,
    // Status
    error: AppPalette.error,
    onError: AppPalette.white,
    // Semantic Refinement
    secondary: Color(0xFFA5A5A5),
    secondaryContainer: Color(0xFFE6E6E6),
    primaryContainer: AppPalette.legacyPrimary200,
    onPrimaryContainer: AppPalette.black,
    inverseOnSurface: Color(0xCCFFFFFF),
    timelineGridDivider: Color(0x19989898),
    timelineGroupBorder: Color(0xCCAFD3CE),
    timelineNowIndicator: Color(0xFFF44336),
    warning: Color(0xFFFF9526),
    success: AppPalette.legacyPrimary, // kLightGreenColor
    onSuccess: AppPalette.white,
  );

  // ===== DARK THEME =====
  static const AppColors dark = AppColors(
    // Brand
    primary: AppPalette.primaryLight,
    selectedIndicatorColor: AppPalette.primaryLight,
    unselectedIndicatorColor: AppPalette.gray500,
    onPrimary: AppPalette.darkSurface,
    tertiary: AppPalette.primaryLight,
    onTertiary: Color(0xFF1B2B28),
    // Surfaces
    surface: AppPalette.darkSurface,
    surfaceContainer: Color(0xFF252525),
    surfaceContainerHigh: Color(0xFF2C2C2C),
    surfaceContainerLowest: Colors.transparent,
    // Text/Icons
    onSurface: AppPalette.darkTextPrimary,
    onSurfaceSecondary: Color(0xFFB3B3B3),
    onSurfaceTertiary: Color(0xFF8A8A8A),
    onSurfaceDisabled: Color(0xFF5C5C5C),
    // Borders/Outlines
    outline: AppPalette.darkOutline,
    outlineVariant: Color(0xFF2E2E2E),
    // Selection
    selectedBackground: AppPalette.primaryLight,
    onSelected: AppPalette.darkSurface,
    disabledBackground: Color(0xFF2E2E2E),
    // Selected card (flips bg)
    selectedCardBackground: AppPalette.white,
    onSelectedCard: AppPalette.black,
    // Special
    shadow: Color(0x40000000),
    // Status
    error: AppPalette.red400,
    onError: AppPalette.darkSurface,
    // Semantic Refinement
    secondary: AppPalette.primaryLight,
    secondaryContainer: Color(0xFF1B2B28),
    primaryContainer: Color(0xFF1B2B28),
    onPrimaryContainer: Colors.white,
    inverseOnSurface: Color(0x66FFFFFF),
    timelineGridDivider: Color(0x0DFFFFFF),
    timelineGroupBorder: Color(0x99D9EAEB),
    timelineNowIndicator: AppPalette.red400,
    warning: Color(0xFFFFB74D),
    success: AppPalette.green,
    onSuccess: AppPalette.white,
  );
}
