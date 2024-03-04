import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/snack_bar/app_snack_bar.dart';

class GlobalNavigationObserver extends AutoRouterObserver {
  /// Close snackbar if it is open.
  void _closeSnackBar() => SnackbarController.isSnackbarBeingShown
      ? SnackbarController.closeCurrentSnackbar()
      : null;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.d('didPush\nRoute: $route\nPrevious Route: $previousRoute');
    _closeSnackBar();
  }

  @override
  void didStopUserGesture() => logger.d('didStopUserGesture');

  @override
  void didStartUserGesture(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) =>
      logger.d(
        'didStartUserGesture\nRoute: $route\nPrevious Route: $previousRoute',
      );

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    logger.d('didReplace\nNew Route: $newRoute\nOld Route: $oldRoute');
    _closeSnackBar();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      logger.d('didRemove\nRoute: $route\nPrevious Route: $previousRoute');

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.d('didPop\nRoute: $route\nPrevious Route: $previousRoute');
    _closeSnackBar();
  }

  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) {
    logger
        .d('didChangeTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
    _closeSnackBar();
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) {
    logger.d('didInitTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
  }
}
