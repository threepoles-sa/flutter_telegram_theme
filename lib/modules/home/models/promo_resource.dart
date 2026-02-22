import 'package:json_annotation/json_annotation.dart';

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

  const PromoResource({
    required this.path,
    this.actionType = PromoActionType.none,
    this.actionValue,
    this.title,
  });

  factory PromoResource.fromJson(Map<String, dynamic> json) =>
      _$PromoResourceFromJson(json);

  Map<String, dynamic> toJson() => _$PromoResourceToJson(this);

  /// Creates a simple promo resource with just an image (no action)
  factory PromoResource.simple(String path) =>
      PromoResource(path: path, actionType: PromoActionType.none);

  /// Creates a promo resource with internal navigation
  factory PromoResource.internal({
    required String path,
    required String route,
    String? title,
  }) => PromoResource(
    path: path,
    actionType: PromoActionType.internal,
    actionValue: route,
    title: title,
  );

  /// Creates a promo resource with external URL
  factory PromoResource.external({
    required String path,
    required String url,
    String? title,
  }) => PromoResource(
    path: path,
    actionType: PromoActionType.external,
    actionValue: url,
    title: title,
  );

  bool get hasAction =>
      actionType != PromoActionType.none && actionValue != null;
}
