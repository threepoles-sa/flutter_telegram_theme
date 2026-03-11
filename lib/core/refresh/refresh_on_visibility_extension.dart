import 'dart:developer' as developer;
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'refresh_manager.dart';
import 'stale_key.dart';

extension RefreshOnVisibilityExtension on Widget {
  /// Wraps the widget in a [VisibilityDetector].
  /// When the widget becomes substantially visible (≥90%), it checks
  /// if the [RefreshManager] has the given [key] marked as stale.
  /// If it is stale, it calls [onRefresh] and consumes the stale flag.
  Widget refreshOn({required StaleKey key, required VoidCallback onRefresh}) {
    return VisibilityDetector(
      key: ValueKey<String>('RefreshOnVisibilityDetector_${key.name}'),
      onVisibilityChanged: (VisibilityInfo info) {
        if (info.visibleFraction >= 0.9) {
          if (GetIt.I.isRegistered<RefreshManager>()) {
            final RefreshManager manager = GetIt.I<RefreshManager>();
            if (manager.consumeIfStale(key)) {
              developer.log(
                '--==--==-- refreshOn extension: Triggering refresh for ${key.name}',
              );
              onRefresh();
            }
          }
        }
      },
      child: this,
    );
  }
}
