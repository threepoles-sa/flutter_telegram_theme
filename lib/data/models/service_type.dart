import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/service_type.freezed.dart';

part 'service_type.g.dart';

@freezed
class ServiceType with _$ServiceType {
  const ServiceType._();

  const factory ServiceType({
    required String id,
    required String arName,
    required String enName,
  }) = _ServiceType;

  String getName(String languageCode) => languageCode == 'ar' ? arName : enName;

  factory ServiceType.fromJson(Map<String, Object?> json) =>
      _$ServiceTypeFromJson(json);
}
