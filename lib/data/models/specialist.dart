import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/specialist.freezed.dart';

part 'specialist.g.dart';

@freezed
class Specialist with _$Specialist {
  factory Specialist({
    required String name,
    required String id,

    /// Nationality code (eg. EG, SA, etc.).
    required String nationality,

    /// In minutes.
    required int avgWaitTime,
    required String phoneNumber,
    required bool active,
    required String salonId,
    String? imageUrl,
  }) = _Specialist;

  factory Specialist.fromJson(Map<String, Object?> json) =>
      _$SpecialistFromJson(json);
}
