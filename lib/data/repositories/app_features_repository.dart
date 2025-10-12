import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:salon_template/constants/remote_config_keys.dart';

final class AppFeaturesRepository {
  // A map to hold the feature flags
  // - Feature name
  // - Is feature enabled
  late final Map<String, bool> _features;

  AppFeaturesRepository() {
    final String rawString = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.featureFlags,
    );

    try {
      final dynamic decoded = json.decode(rawString);
      if (decoded is Map<String, dynamic>) {
        _features = decoded.map<String, bool>((String k, dynamic v) {
          if (v is bool) {
            return MapEntry(k, v);
          }
          if (v is String) {
            return MapEntry(k, v.toLowerCase() == 'true');
          }
          if (v is num) {
            return MapEntry(k, v != 0);
          }
          return MapEntry(k, false);
        });
      } else {
        _features = <String, bool>{};
      }
    } catch (_) {
      _features = <String, bool>{};
    }
  }

  /// Returns true when the given feature flag is enabled. Defaults to false.
  bool _isEnabled(String featureKey) => _features[featureKey] ?? false;

  bool get isAutoSendInvoiceEnabled => _isEnabled('auto_send_invoice');

  bool get isHelpCenterEnabled => _isEnabled('help_center');
}
