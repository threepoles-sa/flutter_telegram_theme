import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:three_poles_core_app/global.dart';

class GlobalNavigationObserver extends AutoRouterObserver {
  @override
  Future<void> didPush(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) async {
    logger.d('didPush\nRoute: $route\nPrevious Route: $previousRoute');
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
  }

  @override
  Future<void> didChangeTabRoute(
    TabPageRoute route,
    TabPageRoute previousRoute,
  ) async {
    logger
        .d('didChangeTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) {
    logger.d('didInitTabRoute\nRoute: $route\nPrevious Route: $previousRoute');
  }
}
