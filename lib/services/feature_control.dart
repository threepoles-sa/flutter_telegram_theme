import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:salon_template/global.dart';

/// FeatureControl service
///
/// Reads a JSON structure from Firebase Remote Config (key: `feature_control`)
/// and provides simple typed accessors and caching similar to `UIRemoteElements`.
class FeatureControl {
  static FeatureControl? _instance;
  static FirebaseRemoteConfig get _remoteConfig =>
      FirebaseRemoteConfig.instance;

  Map<String, dynamic>? _cachedConfig;

  FeatureControl._();

  /// Singleton instance
  static FeatureControl get instance {
    _instance ??= FeatureControl._();
    return _instance!;
  }

  /// Initialize and clear local cache (keeps API compatibility)
  static Future<void> init() async {
    instance._cachedConfig = null;
  }

  /// Raw parsed config map
  Map<String, dynamic> get _config {
    if (_cachedConfig != null) {
      return _cachedConfig!;
    }

    try {
      final String jsonStr = _remoteConfig.getString('feature_control');
      if (jsonStr.isNotEmpty) {
        _cachedConfig = json.decode(jsonStr) as Map<String, dynamic>;
        return _cachedConfig!;
      }
    } catch (e) {
      debugPrint('Error parsing feature_control config: $e');
    }
    return <String, dynamic>{};
  }

  /// Generic getter that prefers a flat JSON structure where keys exist at
  /// the top-level (e.g. `{ "filter_user_manually": true }`).
  ///
  /// Backwards compatible with `{ "features": { ... } }` and
  /// `{ "sections": { section: { data: { ... } } } }`.
  dynamic getFeature(String key, {String? section}) {
    final Map<String, dynamic> config = _config;

    // 1) Prefer top-level key (flat JSON like { "filter_user_manually": true })
    if (config.containsKey(key)) {
      return config[key];
    }

    // 2) Try features map if present
    final dynamic featuresMap = config['features']?[key];
    if (featuresMap != null) {
      return featuresMap;
    }

    // 3) Sectioned config: section -> data|features -> key
    if (section != null) {
      final sectionData = config['sections']?[section];
      if (sectionData != null) {
        final dynamic dataValue = sectionData['data']?[key];
        if (dataValue != null) {
          return dataValue;
        }
        if (sectionData['features'] != null) {
          final dynamic f = sectionData['features'][key];
          if (f != null) {
            return f;
          }
        }
      }
    }

    return null;
  }

  /// Typed boolean getter for features. Returns false when not present.
  bool isFeatureEnabled(
    String key, {
    String? section,
    bool defaultValue = false,
  }) {
    final dynamic value = getFeature(key, section: section);
    if (value == null) {
      return defaultValue;
    }
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final String s = value.trim().toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes' || s == 'enabled') {
        return true;
      }
      if (s == 'false' || s == '0' || s == 'no' || s == 'disabled')
        return false;
    }
    return defaultValue;
  }

  /// Retrieve as string
  String? getFeatureString(String key, {String? section}) {
    final dynamic v = getFeature(key, section: section);
    if (v == null) {
      return null;
    }
    return v.toString();
  }

  /// Retrieve as int
  int? getFeatureInt(String key, {String? section}) {
    final dynamic v = getFeature(key, section: section);
    if (v == null) {
      return null;
    }
    if (v is int) {
      return v;
    }
    if (v is num) {
      return v.toInt();
    }
    if (v is String) {
      return int.tryParse(v);
    }
    return null;
  }

  /// Get a map representing a section (or empty map)
  Map<String, dynamic> getSection(String section) {
    final Map<String, dynamic> config = _config;
    final dynamic sectionData = config['sections']?[section];
    if (sectionData is Map<String, dynamic>) {
      return sectionData;
    }
    return <String, dynamic>{};
  }

  /// Refresh remote config and clear cache
  Future<void> refresh() async {
    await _remoteConfig.fetch();
    await _remoteConfig.activate();
    _cachedConfig = null;
  }

  /// Clear cached config
  void clearCache() {
    _cachedConfig = null;
  }
}

/// Static helper for quick access to features
class Features {
  Features._();

  static FeatureControl get remote => FeatureControl.instance;

  /// Check if a feature is enabled
  static bool isEnabled(
    String key, {
    String? section,
    bool defaultValue = false,
  }) => remote.isFeatureEnabled(
    key,
    section: section,
    defaultValue: defaultValue,
  );

  /// Get raw feature value
  static dynamic value(String key, {String? section}) =>
      remote.getFeature(key, section: section);

  /// Get string feature
  static String? string(String key, {String? section}) =>
      remote.getFeatureString(key, section: section);

  /// Get int feature
  static int? integer(String key, {String? section}) =>
      remote.getFeatureInt(key, section: section);

  /// Convenience accessor for the `support_contact_url` feature (string).
  static String? supportContactUrl({String? section}) =>
      remote.getFeatureString('support_contact_url', section: section);

  /// Convenience boolean accessor for the `campaign` feature flag.
  static bool campaignEnabled({String? section, bool defaultValue = false}) =>
      remote.isFeatureEnabled(
        'campaign',
        section: section,
        defaultValue: defaultValue,
      );

  /// Convenience boolean accessor for `manage_eid_campaign`.
  static bool manageEidCampaign({String? section, bool defaultValue = false}) =>
      remote.isFeatureEnabled(
        'manage_eid_campaign',
        section: section,
        defaultValue: defaultValue,
      );

  /// Promotional URL for the campaign (string).
  static String? campaignPromotionalUrl() =>
      remote.getFeatureString('campaign_promotional_url');

  /// URL for salons Eid campaign (string). This feature is used by the
  /// campaign module when constructing Eid-specific links.
  static String? salonsEidCampaignUrl() =>
      remote.getFeatureString('salons_eid_campaign_url');
}

extension FeatureControlExtension on FeatureControl {
  /// Check if the manual user filtering feature is enabled
  bool get isManualUserFilteringEnabled =>
      isFeatureEnabled('filter_user_manually', defaultValue: false);

  /// Check if customer site management feature is enabled
  bool get isCustomerSiteManagementEnabled =>
      flavor.isNotProduction ||
      isFeatureEnabled('customer_site_management', defaultValue: false);

  /// Support contact URL (string) from the remote config.
  String? get supportContactUrl => getFeatureString('support_contact_url');

  /// Feature flag enabling the overall campaign system
  bool get isCampaignEnabled =>
      isFeatureEnabled('campaign', defaultValue: false);

  /// Feature flag for managing Eid campaign specifically
  bool get canManageEidCampaign =>
      isFeatureEnabled('manage_eid_campaign', defaultValue: false);

  /// Campaign promotional link (if provided)
  String? get campaignPromotionalUrl =>
      getFeatureString('campaign_promotional_url');

  /// Salons Eid campaign URL (string) from remote config.
  String? get salonsEidCampaignUrl =>
      getFeatureString('salons_eid_campaign_url');
}
