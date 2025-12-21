import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/routes/app_router.dart';

/// Helper class for smart navigation, especially for handling back navigation
/// after page refresh on web where browser history is reset.
class NavigationHelper {
  NavigationHelper._();

  /// Gets the fallback route for the current route from centralized map.
  /// Returns NavigationBarRoute() if no fallback is defined.
  static PageRouteInfo<dynamic> _getFallbackForRoute(String routeName) {
    // Remove 'Route' suffix if present to match the map keys
    final String cleanName = routeName.replaceAll('Route', '');
    final fallbackBuilder = AppRouter.routeFallbacks[cleanName];
    return fallbackBuilder?.call() ?? NavigationBarRoute();
  }

  /// Navigates back intelligently:
  /// - If router can pop (history exists), performs maybePop()
  /// - If router cannot pop (e.g., after page refresh), navigates to
  ///   the fallback route defined in AppRouter.routeFallbacks
  ///
  /// [context] - BuildContext for accessing the router
  static void smartPop(BuildContext context) {
    final StackRouter router = context.router;
    if (router.canPop()) {
      router.maybePop();
    } else {
      // Look up fallback from centralized map based on current route
      final String currentRouteName = router.current.name;
      final PageRouteInfo<dynamic> fallback =
          _getFallbackForRoute(currentRouteName);
      router.replaceAll(<PageRouteInfo<dynamic>>[fallback]);
    }
  }

  /// Builds a smart back button for AppBar.leading
  ///
  /// This widget shows a back arrow button that:
  /// - Pops normally if there's navigation history
  /// - Navigates to the parent route defined in AppRouter.routeFallbacks
  ///   if there's no history (e.g., after page refresh)
  ///
  /// [context] - BuildContext for accessing the router
  /// [onWillPop] - Optional callback executed before navigation
  static Widget buildBackButton(
    BuildContext context, {
    VoidCallback? onWillPop,
  }) =>
      IconButton(
        icon: const BackButtonIcon(),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () {
          onWillPop?.call();
          smartPop(context);
        },
      );
}
