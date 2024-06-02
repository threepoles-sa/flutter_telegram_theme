import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/snack_bar/app_snack_bar.dart';

class GlobalNavigationObserver extends AutoRouterObserver {
  /// Close snackbar if it is open.
  Future<void> _closeSnackBar() async => SnackbarController.isSnackbarBeingShown
      ? await SnackbarController.closeCurrentSnackbar()
      : null;

  @override
  Future<void> didPush(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) async {
    logger.d('didPush\nRoute: $route\nPrevious Route: $previousRoute');
    await _closeSnackBar();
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
  Future<void> didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) async {
    logger.d('didReplace\nNew Route: $newRoute\nOld Route: $oldRoute');
    await _closeSnackBar();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      logger.d('didRemove\nRoute: $route\nPrevious Route: $previousRoute');

  @override
  Future<void> didPop(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) async {
    logger.d('didPop\nRoute: $route\nPrevious Route: $previousRoute');
    await _closeSnackBar();
  }

  @override
  Future<void> didChangeTabRoute(
    TabPageRoute route,
    TabPageRoute previousRoute,
  ) async {
    logger
        .d('didChangeTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
    await _closeSnackBar();
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) {
    logger.d('didInitTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
  }
}
