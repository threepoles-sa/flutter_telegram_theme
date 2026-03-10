import 'package:json_annotation/json_annotation.dart';
import 'package:salon_template/helper/permission_helper.dart';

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

  /// permission keys required for banner to be shown at all (any)
  final List<String>? showPermissions;

  /// permission keys required to perform action when tapped (any)
  final List<String>? interactPermissions;

  const PromoResource({
    required this.path,
    this.actionType = PromoActionType.none,
    this.actionValue,
    this.title,
    this.showPermissions,
    this.interactPermissions,
  });

  factory PromoResource.fromJson(Map<String, dynamic> json) =>
      _$PromoResourceFromJson(json);

  Map<String, dynamic> toJson() => _$PromoResourceToJson(this);

  /// Creates a simple promo resource with just an image (no action)
  factory PromoResource.simple(
    String path, {
    List<String>? showPermissions,
  }) =>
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
    List<String>? showPermissions,
    List<String>? interactPermissions,
  }) => PromoResource(
        path: path,
        actionType: PromoActionType.internal,
        actionValue: route,
        title: title,
        showPermissions: showPermissions,
        interactPermissions: interactPermissions,
      );

  /// Creates a promo resource with external URL
  factory PromoResource.external({
    required String path,
    required String url,
    String? title,
    List<String>? showPermissions,
    List<String>? interactPermissions,
  }) => PromoResource(
        path: path,
        actionType: PromoActionType.external,
        actionValue: url,
        title: title,
        showPermissions: showPermissions,
        interactPermissions: interactPermissions,
      );

  bool get hasAction =>
      actionType != PromoActionType.none && actionValue != null;

  /// whether the current user is allowed to view this banner
  bool get canShow {
    if (showPermissions == null || showPermissions!.isEmpty) {
      return true;
    }
    return showPermissions!.any(PermissionHelper.hasPermission);
  }

  /// whether the current user may interact with the banner
  bool get canInteract {
    if (interactPermissions == null || interactPermissions!.isEmpty) {
      return true;
    }
    return interactPermissions!.any(PermissionHelper.hasPermission);
  }
}
