import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/user.freezed.dart';

part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String name,
    String? id,
    String? salonId,
    String? email,
    String? password,
    @Default(true) bool isSpecialist,
    @Default(true) bool isActivated,
    @Default(false) bool isSupervisor,

    /// Enable account switch.
    @Default(false) bool canSwitch,
    @Default(true) bool canQuickLogin,
    String? birthday,
    String? phoneNumber,

    /// Average time in minutes.
    @Default(0) int aveTime,
    String? nationality,
    String? imgUrl,
  }) = _User;

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);
}
