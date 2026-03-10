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

    /// Background for bottom sheets and dialogs
    required this.surfaceSheet,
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

    // ===== Newly Added =====
    required this.errorContainer,
    required this.infoCardHeader,
    required this.info,
    required this.unselectedBackground,
    // Onboarding theme colors
    required this.onboardingCardBackground,
    required this.onboardingCardBorder,

    // ===== New Reservation Helpers =====
    required this.timelineStatusBackground,
    required this.warningContainer,
    required this.warningBorder,
    required this.successContainer,
    required this.successBorder,
    required this.updateButtonBackground,
    // ===== Setup Sheet & UI Polish =====
    required this.dragHandle,
    required this.dragHandleMuted,
    required this.onSurfaceVariant,
    required this.onSurfaceHint,
    required this.statusSuccess,
    required this.successIndicatorContainer,
    required this.successIndicatorContainerHigh,
    required this.primaryContainerSubtle,
    required this.primaryContainerMuted,
    required this.primaryOutline,
    required this.primaryOutlineMedium,
    required this.cardBorderSubtle,
    required this.inputBorder,
    required this.primaryVariant,
    required this.pinCellBackground,
    required this.pageGradientStart,
    required this.pageGradientEnd,
    required this.tooltipBorder,

    // ===== Salon Settings & Shared Widgets =====
    required this.mapOverlayScrim,
    required this.onOnboardingCard,

    required this.infoContainer,

    required this.statusInProgress,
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

  /// Background for bottom sheets and dialogs
  final Color surfaceSheet;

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

  // ===== Newly Added =====
  /// Error container background
  final Color errorContainer;

  /// InfoCard header background
  final Color infoCardHeader;

  /// Information/Secondary brand color
  final Color info;

  /// Unselected control background (buttons, toggles in unselected state)
  final Color unselectedBackground;

  // ===== Onboarding Theme =====
  /// Onboarding card background (translucent white/dark)
  final Color onboardingCardBackground;

  /// Onboarding card border color (translucent white/dark)
  final Color onboardingCardBorder;

  // ===== New Reservation Helpers =====
  /// Timeline status indicator background (yellow warning)
  final Color timelineStatusBackground;

  /// Warning/alert container background (orange @ 10% opacity)
  final Color warningContainer;

  /// Warning/alert container border (orange @ 30% opacity)
  final Color warningBorder;

  /// Success/confirmation background (green @ 15% opacity)
  final Color successContainer;

  /// Success/confirmation border (green @ 30% opacity)
  final Color successBorder;

  /// Update button background (semi-transparent gray/white)
  final Color updateButtonBackground;

  // ===== Setup Sheet & UI Polish =====
  /// Bottom sheet drag handle indicator
  final Color dragHandle;

  /// Translucent progress/indicator track (30% opacity dragHandle)
  final Color dragHandleMuted;

  /// Hint, caption, secondary action text (between onSurfaceTertiary and secondary)
  final Color onSurfaceVariant;

  /// Placeholder / disabled hint text (between onSurfaceSecondary and onSurfaceVariant)
  final Color onSurfaceHint;

  /// Bright green for confirmed/completed state icons and checkmarks
  final Color statusSuccess;

  /// 10% bright-green tint container background for success icons
  final Color successIndicatorContainer;

  /// 20% bright-green tint — inner avatar circle inside success containers
  final Color successIndicatorContainerHigh;

  /// 5% primary tint panel background (informational / requirements panels)
  final Color primaryContainerSubtle;

  /// 10% primary tint background for chips, avatars, step-title pills
  final Color primaryContainerMuted;

  /// 20% primary-tint border for panels and containers
  final Color primaryOutline;

  /// 30% primary-tint border for pills and selected category chips
  final Color primaryOutlineMedium;

  /// Faint gray card list item border
  final Color cardBorderSubtle;

  /// Form input field border stroke
  final Color inputBorder;

  /// Darker primary teal accent for availability/confirmed state icons
  final Color primaryVariant;

  /// Background color for OTP/PIN input cells in unfilled/idle state
  final Color pinCellBackground;

  /// Page gradient top stop (primary-tinted light surface)
  final Color pageGradientStart;

  /// Page gradient bottom stop (near-white/dark base surface)
  final Color pageGradientEnd;

  /// Border color for tooltip decoration panels
  final Color tooltipBorder;

  // ===== Salon Settings & Shared Widgets =====
  /// Semi-transparent black scrim over map/photo backgrounds — invariant across themes
  final Color mapOverlayScrim;

  /// Text color on invariant dark onboarding card background — always white
  final Color onOnboardingCard;

  final Color infoContainer;

  final Color statusInProgress;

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
    Color? surfaceSheet,
    Color? timelineGridDivider,
    Color? timelineGroupBorder,
    Color? timelineNowIndicator,
    Color? warning,
    Color? success,
    Color? onSuccess,

    Color? errorContainer,
    Color? infoCardHeader,
    Color? info,
    Color? unselectedBackground,
    Color? onboardingCardBackground,
    Color? onboardingCardBorder,

    Color? timelineStatusBackground,
    Color? warningContainer,
    Color? warningBorder,
    Color? successContainer,
    Color? successBorder,
    Color? updateButtonBackground,
    Color? dragHandle,
    Color? dragHandleMuted,
    Color? onSurfaceVariant,
    Color? onSurfaceHint,
    Color? statusSuccess,
    Color? successIndicatorContainer,
    Color? successIndicatorContainerHigh,
    Color? primaryContainerSubtle,
    Color? primaryContainerMuted,
    Color? primaryOutline,
    Color? primaryOutlineMedium,
    Color? cardBorderSubtle,
    Color? inputBorder,
    Color? primaryVariant,
    Color? pinCellBackground,
    Color? pageGradientStart,
    Color? pageGradientEnd,
    Color? tooltipBorder,
    Color? mapOverlayScrim,
    Color? onOnboardingCard,
    Color? infoContainer,
    Color? statusInProgress,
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

    errorContainer: errorContainer ?? this.errorContainer,
    infoCardHeader: infoCardHeader ?? this.infoCardHeader,
    info: info ?? this.info,
    surfaceSheet: surfaceSheet ?? this.surfaceSheet,
    unselectedBackground: unselectedBackground ?? this.unselectedBackground,
    onboardingCardBackground:
        onboardingCardBackground ?? this.onboardingCardBackground,
    onboardingCardBorder: onboardingCardBorder ?? this.onboardingCardBorder,

    timelineStatusBackground:
        timelineStatusBackground ?? this.timelineStatusBackground,
    warningContainer: warningContainer ?? this.warningContainer,
    warningBorder: warningBorder ?? this.warningBorder,
    successContainer: successContainer ?? this.successContainer,
    successBorder: successBorder ?? this.successBorder,
    updateButtonBackground:
        updateButtonBackground ?? this.updateButtonBackground,
    dragHandle: dragHandle ?? this.dragHandle,
    dragHandleMuted: dragHandleMuted ?? this.dragHandleMuted,
    onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
    onSurfaceHint: onSurfaceHint ?? this.onSurfaceHint,
    statusSuccess: statusSuccess ?? this.statusSuccess,
    successIndicatorContainer:
        successIndicatorContainer ?? this.successIndicatorContainer,
    successIndicatorContainerHigh:
        successIndicatorContainerHigh ?? this.successIndicatorContainerHigh,
    primaryContainerSubtle:
        primaryContainerSubtle ?? this.primaryContainerSubtle,
    primaryContainerMuted: primaryContainerMuted ?? this.primaryContainerMuted,
    primaryOutline: primaryOutline ?? this.primaryOutline,
    primaryOutlineMedium: primaryOutlineMedium ?? this.primaryOutlineMedium,
    cardBorderSubtle: cardBorderSubtle ?? this.cardBorderSubtle,
    inputBorder: inputBorder ?? this.inputBorder,
    primaryVariant: primaryVariant ?? this.primaryVariant,
    pinCellBackground: pinCellBackground ?? this.pinCellBackground,
    pageGradientStart: pageGradientStart ?? this.pageGradientStart,
    pageGradientEnd: pageGradientEnd ?? this.pageGradientEnd,
    tooltipBorder: tooltipBorder ?? this.tooltipBorder,
    mapOverlayScrim: mapOverlayScrim ?? this.mapOverlayScrim,
    onOnboardingCard: onOnboardingCard ?? this.onOnboardingCard,
    infoContainer: infoContainer ?? this.infoContainer,
    statusInProgress: statusInProgress ?? this.statusInProgress,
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
      secondaryContainer: Color.lerp(
        secondaryContainer,
        other.secondaryContainer,
        t,
      )!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      inverseOnSurface: Color.lerp(
        inverseOnSurface,
        other.inverseOnSurface,
        t,
      )!,
      timelineGridDivider: Color.lerp(
        timelineGridDivider,
        other.timelineGridDivider,
        t,
      )!,
      timelineGroupBorder: Color.lerp(
        timelineGroupBorder,
        other.timelineGroupBorder,
        t,
      )!,
      timelineNowIndicator: Color.lerp(
        timelineNowIndicator,
        other.timelineNowIndicator,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,

      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      infoCardHeader: Color.lerp(infoCardHeader, other.infoCardHeader, t)!,
      info: Color.lerp(info, other.info, t)!,
      surfaceSheet: Color.lerp(surfaceSheet, other.surfaceSheet, t)!,
      unselectedBackground: Color.lerp(
        unselectedBackground,
        other.unselectedBackground,
        t,
      )!,
      onboardingCardBackground: Color.lerp(
        onboardingCardBackground,
        other.onboardingCardBackground,
        t,
      )!,
      onboardingCardBorder: Color.lerp(
        onboardingCardBorder,
        other.onboardingCardBorder,
        t,
      )!,

      timelineStatusBackground: Color.lerp(
        timelineStatusBackground,
        other.timelineStatusBackground,
        t,
      )!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      updateButtonBackground: Color.lerp(
        updateButtonBackground,
        other.updateButtonBackground,
        t,
      )!,
      dragHandle: Color.lerp(dragHandle, other.dragHandle, t)!,
      dragHandleMuted: Color.lerp(dragHandleMuted, other.dragHandleMuted, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      onSurfaceHint: Color.lerp(onSurfaceHint, other.onSurfaceHint, t)!,
      statusSuccess: Color.lerp(statusSuccess, other.statusSuccess, t)!,
      successIndicatorContainer: Color.lerp(
        successIndicatorContainer,
        other.successIndicatorContainer,
        t,
      )!,
      successIndicatorContainerHigh: Color.lerp(
        successIndicatorContainerHigh,
        other.successIndicatorContainerHigh,
        t,
      )!,
      primaryContainerSubtle: Color.lerp(
        primaryContainerSubtle,
        other.primaryContainerSubtle,
        t,
      )!,
      primaryContainerMuted: Color.lerp(
        primaryContainerMuted,
        other.primaryContainerMuted,
        t,
      )!,
      primaryOutline: Color.lerp(primaryOutline, other.primaryOutline, t)!,
      primaryOutlineMedium: Color.lerp(
        primaryOutlineMedium,
        other.primaryOutlineMedium,
        t,
      )!,
      cardBorderSubtle: Color.lerp(
        cardBorderSubtle,
        other.cardBorderSubtle,
        t,
      )!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      primaryVariant: Color.lerp(primaryVariant, other.primaryVariant, t)!,
      pinCellBackground: Color.lerp(
        pinCellBackground,
        other.pinCellBackground,
        t,
      )!,
      pageGradientStart: Color.lerp(
        pageGradientStart,
        other.pageGradientStart,
        t,
      )!,
      pageGradientEnd: Color.lerp(pageGradientEnd, other.pageGradientEnd, t)!,
      tooltipBorder: Color.lerp(tooltipBorder, other.tooltipBorder, t)!,
      mapOverlayScrim: Color.lerp(mapOverlayScrim, other.mapOverlayScrim, t)!,
      onOnboardingCard: Color.lerp(
        onOnboardingCard,
        other.onOnboardingCard,
        t,
      )!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      statusInProgress: Color.lerp(
        statusInProgress,
        other.statusInProgress,
        t,
      )!,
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
    surfaceSheet: AppPalette.white,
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

    errorContainer: Color(0x1AF44336), // AppPalette.error with 10% alpha
    infoCardHeader: Color(0xFFF7FBFA), // previously kPrimaryColor100
    info: Color(0xFF2283FA),
    unselectedBackground: Color(0xFFE7E7E7),

    onboardingCardBackground: Color(0x14FFFFFF), // Invariant: 14% white opacity
    onboardingCardBorder: Color(0x1FFFFFFF), // Invariant: 31% white opacity
    // New Reservation Helpers
    timelineStatusBackground: Color(0xFFFEBF21), // kYellow
    warningContainer: Color(0x1AFF9526), // Colors.orange @ 10% opacity
    warningBorder: Color(0x4DFF9526), // Colors.orange @ 30% opacity
    successContainer: Color(0x2659A096), // kDarkGreenColor @ 15% opacity
    successBorder: Color(0x4D59A096), // kDarkGreenColor @ 30% opacity
    updateButtonBackground: Color(0xB3FFFFFF), // Colors.white @ 70% opacity
    dragHandle: Color(0xFF989898),
    dragHandleMuted: Color(0x4D989898),
    onSurfaceVariant: Color(0xFF727272),
    onSurfaceHint: Color(0xFF666666),
    statusSuccess: Color(0xFF2BC761),
    successIndicatorContainer: Color(0x1A2BC761),
    successIndicatorContainerHigh: Color(0x332BC761),
    primaryContainerSubtle: Color(0x0DAFD3CE),
    primaryContainerMuted: Color(0x1AAFD3CE),
    primaryOutline: Color(0x33AFD3CE),
    primaryOutlineMedium: Color(0x4DAFD3CE),
    cardBorderSubtle: Color(0x33989898),
    inputBorder: Color(0xFFD6D6D6),
    primaryVariant: Color(0xFF59A096),
    pinCellBackground: Color(0xFFEFEFF0),
    pageGradientStart: Color(0xFFF7FBFA),
    pageGradientEnd: Color(0xFFF8F8F8),
    tooltipBorder: Color(0xFFEEEDED),
    mapOverlayScrim: Color(0x4D000000),
    onOnboardingCard: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFD2E6F7),
    statusInProgress: Color(0xFF5756D2),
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
    surfaceSheet: AppPalette.darkSheet,
    // Text/Icons
    onSurface: AppPalette.white,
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

    errorContainer: Color(0x26EF5350), // AppPalette.red400 with 15% alpha
    infoCardHeader: Color(
      0xFF2E3331,
    ), // surfaceContainerHigh (0xFF2C2C2C) with subtle green mix
    info: Color(0xFF2283FA),
    unselectedBackground: Color(0xFF3A3A3A),

    onboardingCardBackground: Color(0x14FFFFFF), // Invariant: 14% white opacity
    onboardingCardBorder: Color(0x1FFFFFFF), // Invariant: 31% white opacity
    // New Reservation Helpers
    timelineStatusBackground: Color(0xFFFFB74D), // Lighter yellow for dark mode
    warningContainer: Color(0x1AFFB74D), // Colors.orange (light) @ 10% opacity
    warningBorder: Color(0x4DFFB74D), // Colors.orange (light) @ 30% opacity
    successContainer: Color(
      0x2698C4BB,
    ), // kDarkGreenColor lighter @ 15% opacity
    successBorder: Color(0x4D98C4BB), // kDarkGreenColor lighter @ 30% opacity
    updateButtonBackground: Color(0xB3333333), // Dark gray @ 70% opacity
    dragHandle: Color(0xFF4A4A4A),
    dragHandleMuted: Color(0x4D4A4A4A),
    onSurfaceVariant: Color(0xFF9E9E9E),
    onSurfaceHint: Color(0xFF8A8A8A),
    statusSuccess: Color(0xFF4CAF50),
    successIndicatorContainer: Color(0x1A4CAF50),
    successIndicatorContainerHigh: Color(0x334CAF50),
    primaryContainerSubtle: Color(0x0DD9EAEB),
    primaryContainerMuted: Color(0x1AD9EAEB),
    primaryOutline: Color(0x33D9EAEB),
    primaryOutlineMedium: Color(0x4DD9EAEB),
    cardBorderSubtle: Color(0x334A4A4A),
    inputBorder: Color(0xFF3D3D3D),
    primaryVariant: Color(0xFF7BB8AF),
    pinCellBackground: Color(0xFF2C2C2C),
    pageGradientStart: Color(0xFF1D2422),
    pageGradientEnd: Color(0xFF121212),
    tooltipBorder: Color(0xFF3D3D3D),
    mapOverlayScrim: Color(0x4D000000),
    onOnboardingCard: Color(0xFFFFFFFF),
    infoContainer: Color(0xFF142335),
    statusInProgress: Color(0xFF7C78E6),
  );
}
