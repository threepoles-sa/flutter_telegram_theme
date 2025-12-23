import 'package:flutter/material.dart';
import 'package:salon_template/helper/navigation_fallback_helper.dart';

/// Deprecated: Use NavigationFallbackHelper instead.
///
/// This class is kept for backward compatibility but delegates
/// all functionality to NavigationFallbackHelper.
///
/// @deprecated Use [NavigationFallbackHelper] directly for new code.
class NavigationHelper {
  NavigationHelper._();

  /// Navigates back intelligently.
  /// @deprecated Use [NavigationFallbackHelper.smartPop] instead.
  static void smartPop(BuildContext context) =>
      NavigationFallbackHelper.smartPop(context);

  /// Builds a smart back button for AppBar.leading.
  /// @deprecated Use [NavigationFallbackHelper.buildBackButton] instead.
  static Widget buildBackButton(
    BuildContext context, {
    VoidCallback? onWillPop,
  }) => NavigationFallbackHelper.buildBackButton(context, onWillPop: onWillPop);
}
