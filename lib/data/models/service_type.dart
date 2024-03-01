import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/extensions/string_extension.dart';

part 'freezed/service_type.freezed.dart';

part 'service_type.g.dart';

/// The [ServiceType] class represents the available service types on the database of the platform(Sharik).
///
@freezed
class ServiceType with _$ServiceType {
  const factory ServiceType({
    String? id,
    String? arName,
    String? enName,
  }) = _ServiceType;

  const ServiceType._();

  /// Returns the service name for the given [languageCode] of current device locale.
  String? getName(String languageCode) => languageCode == 'ar'
      ? arName.isBlank
          ? enName
          : arName
      : enName.isBlank
          ? arName
          : enName;

  factory ServiceType.fromJson(Map<String, Object?> json) =>
      _$ServiceTypeFromJson(json);
}
