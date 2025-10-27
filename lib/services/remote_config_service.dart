import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/global.dart';

class RemoteConfigService {
  RemoteConfigService();

  FirebaseRemoteConfig get _rc => FirebaseRemoteConfig.instance;

  static const Map<String, String> _defaultClientSite = <String, String>{
    'staging': 'https://staging-customer.shareek.app/',
    'production': 'https://customer.shareek.app/',
  };

  String getClientSiteBaseUrl() {
    try {
      final String raw = _rc.getString(RemoteConfigKeys.clientSiteUrl);
      if (raw.isNotEmpty) {
        final Map<String, dynamic> parsed =
            jsonDecode(raw) as Map<String, dynamic>;
        final String envKey = flavor.isProduction ? 'production' : 'staging';
        final String? candidate = parsed[envKey] as String?;
        if (candidate != null && candidate.isNotEmpty) {
          return candidate;
        }
      }
    } catch (_) {}

    final String envKey = flavor.isProduction ? 'production' : 'staging';
    return _defaultClientSite[envKey]!;
  }
}
