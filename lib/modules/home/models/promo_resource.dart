import 'package:json_annotation/json_annotation.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

part 'promo_resource.g.dart';

enum PromoActionType {
  @JsonValue('none')
  none,
  @JsonValue('internal')
  internal,
  @JsonValue('external')
  external,
}

@JsonSerializable()
class PromoResource {
  /// Image path or URL for the promo banner
  final String path;

  /// Type of action to perform when banner is tapped
  @JsonKey(defaultValue: PromoActionType.none)
  final PromoActionType actionType;

  /// Action value: route name for internal navigation or URL for external links
  final String? actionValue;

  /// Optional title for accessibility
  final String? title;

  /// Minimum app version required to show this banner (inclusive, semver e.g. "2.1.0").
  /// Banner is hidden when the installed version is below this value.
  final String? minAppVersion;

  /// Maximum app version allowed to show this banner (inclusive, semver e.g. "3.0.0").
  /// Banner is hidden when the installed version is above this value.
  final String? maxAppVersion;

  /// ISO-8601 UTC timestamp after which the banner is no longer shown.
  final DateTime? endsAt;

  /// User roles that may see this banner (any match). Uses [UserRole.value]
  /// strings: 'specialist', 'admin', 'super-admin'.
  /// When null or empty, all roles are allowed.
  final List<String>? userRoles;

  /// Salon statuses for which this banner is shown (any match). Uses
  /// [SalonStatus.value] strings: 'active', 'demo', 'suspended',
  /// 'subscription_expired', 'inactive'.
  /// When null or empty, all statuses are allowed.
  final List<String>? salonStatuses;

  /// When true, the banner is shown only if the salon has an active subscription.
  /// When null or false, subscription status is ignored.
  final bool? subscriptionRequired;

  /// permission keys required for banner to be shown at all (any)
  final List<String>? showPermissions;

  /// permission keys required to perform action when tapped (any)
  final List<String>? interactPermissions;

  const PromoResource({
    required this.path,
    this.actionType = PromoActionType.none,
    this.actionValue,
    this.title,
    this.minAppVersion,
    this.maxAppVersion,
    this.endsAt,
    this.userRoles,
    this.salonStatuses,
    this.subscriptionRequired,
    this.showPermissions,
    this.interactPermissions,
  });

  factory PromoResource.fromJson(Map<String, dynamic> json) =>
      _$PromoResourceFromJson(json);

  Map<String, dynamic> toJson() => _$PromoResourceToJson(this);

  /// Creates a simple promo resource with just an image (no action)
  factory PromoResource.simple(String path, {List<String>? showPermissions}) =>
      PromoResource(
        path: path,
        actionType: PromoActionType.none,
        showPermissions: showPermissions,
      );

  /// Creates a promo resource with internal navigation
  factory PromoResource.internal({
    required String path,
    required String route,
    String? title,
    String? minAppVersion,
    String? maxAppVersion,
    DateTime? endsAt,
    List<String>? userRoles,
    List<String>? salonStatuses,
    bool? subscriptionRequired,
    List<String>? showPermissions,
    List<String>? interactPermissions,
  }) => PromoResource(
    path: path,
    actionType: PromoActionType.internal,
    actionValue: route,
    title: title,
    minAppVersion: minAppVersion,
    maxAppVersion: maxAppVersion,
    endsAt: endsAt,
    userRoles: userRoles,
    salonStatuses: salonStatuses,
    subscriptionRequired: subscriptionRequired,
    showPermissions: showPermissions,
    interactPermissions: interactPermissions,
  );

  /// Creates a promo resource with external URL
  factory PromoResource.external({
    required String path,
    required String url,
    String? title,
    String? minAppVersion,
    String? maxAppVersion,
    DateTime? endsAt,
    List<String>? userRoles,
    List<String>? salonStatuses,
    bool? subscriptionRequired,
    List<String>? showPermissions,
    List<String>? interactPermissions,
  }) => PromoResource(
    path: path,
    actionType: PromoActionType.external,
    actionValue: url,
    title: title,
    minAppVersion: minAppVersion,
    maxAppVersion: maxAppVersion,
    endsAt: endsAt,
    userRoles: userRoles,
    salonStatuses: salonStatuses,
    subscriptionRequired: subscriptionRequired,
    showPermissions: showPermissions,
    interactPermissions: interactPermissions,
  );

  bool get hasAction =>
      actionType != PromoActionType.none && actionValue != null;

  /// whether the current user is allowed to view this banner
  bool get canShow {
    // Expired banners are never shown
    if (endsAt != null && DateTime.now().isAfter(endsAt!)) {
      return false;
    }

    // Version constraints (skipped when current version is not yet cached)
    final String? installedVersion = packageInfo?.version;
    if (installedVersion != null) {
      if (minAppVersion != null &&
          _compareVersions(installedVersion, minAppVersion!) < 0) {
        return false;
      }
      if (maxAppVersion != null &&
          _compareVersions(installedVersion, maxAppVersion!) > 0) {
        return false;
      }
    }

    // Permission-key guard (existing behaviour)
    if (showPermissions != null && showPermissions!.isNotEmpty) {
      if (!showPermissions!.any(PermissionHelper.hasPermission)) {
        return false;
      }
    }

    // User-role guard
    if (userRoles != null && userRoles!.isNotEmpty) {
      final List<UserRole>? roles = PermissionHelper.currentUser?.roles;
      if (roles == null ||
          !roles.any((UserRole r) => userRoles!.contains(r.value))) {
        return false;
      }
    }

    // Salon-status guard
    if (salonStatuses != null && salonStatuses!.isNotEmpty) {
      final SalonStatus? status = PermissionHelper.currentSalon?.status;
      if (status == null || !salonStatuses!.contains(status.value)) {
        return false;
      }
    }

    // Subscription-required guard
    if (subscriptionRequired == true) {
      final SubscriptionRecord? subType =
          PermissionHelper.currentSalon?.subscription;
      if (subType == null || subType.isExpired) {
        return false;
      }
    }

    return true;
  }

  /// whether the current user may interact with the banner
  bool get canInteract {
    if (interactPermissions == null || interactPermissions!.isEmpty) {
      return true;
    }
    return interactPermissions!.any(PermissionHelper.hasPermission);
  }

  /// Compares two semver strings. Returns negative if [a] < [b], 0 if equal,
  /// positive if [a] > [b]. Pre-release / build metadata are stripped.
  static int _compareVersions(String a, String b) {
    List<int> parse(String v) => v
        .split('-')[0]
        .split('+')[0]
        .split('.')
        .map((String p) => int.tryParse(p) ?? 0)
        .toList();

    final List<int> aParts = parse(a);
    final List<int> bParts = parse(b);
    for (int i = 0; i < 3; i++) {
      final int av = i < aParts.length ? aParts[i] : 0;
      final int bv = i < bParts.length ? bParts[i] : 0;
      if (av != bv) {
        return av.compareTo(bv);
      }
    }
    return 0;
  }
}
