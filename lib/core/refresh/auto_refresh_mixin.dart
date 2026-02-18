import 'dart:developer' as developer;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/refresh_key.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';

/// A mixin for [StatefulWidget] states that provides auto-refresh capabilities.
///
/// This mixin subscribes to [AutoRouteObserver] to detect when the screen
/// resumes (becomes visible again after a pop). On resume, it checks the
/// [RefreshManager] for a dirty flag associated with [refreshKey] and
/// calls [onRefresh] if the screen needs data reloading.
mixin AutoRefreshMixin<T extends StatefulWidget> on State<T>
    implements AutoRouteAware {
  /// The [RefreshKey] used to identify this screen's dirty state.
  RefreshKey get refreshKey;

  /// Triggered when the screen resumes and the dirty flag is set.
  ///
  /// Implement this to call your Cubit/Bloc reload logic.
  void onRefresh();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to navigation events
    GetIt.I<GlobalNavigationObserver>().subscribe(
      this,
      context.routeData,
    );
  }

  @override
  void dispose() {
    // Unsubscribe when the screen is disposed
    GetIt.I<GlobalNavigationObserver>().unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // This is called when the route on top of this one is popped
    // and this route becomes visible again.
    final bool isDirty = GetIt.I<RefreshManager>().consumeIfDirty(refreshKey);
    developer.log('--==--==-- AutoRefreshMixin.didPopNext: key=$refreshKey, isDirty=$isDirty');
    if (isDirty) {
      onRefresh();
    }
  }

  @override
  void didPush() {
    // Option: could also check on initial push if needed,
    // though initState usually handles first load.
  }

  @override
  void didPop() {}

  @override
  void didPushNext() {}

  @override
  void didChangeTabRoute(TabPageRoute previousRoute) {
    _checkAndRefresh();
  }

  @override
  void didInitTabRoute(TabPageRoute? previousRoute) {
    _checkAndRefresh();
  }

  void _checkAndRefresh() {
    if (!mounted) return;
    final bool isDirty = GetIt.I<RefreshManager>().consumeIfDirty(refreshKey);
    if (isDirty) {
      onRefresh();
    }
  }
}
