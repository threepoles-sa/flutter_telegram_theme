import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/user.freezed.dart';

part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String name,
    BigInt? id,
    BigInt? salonId,
    String? email,
    String? password,

    /// Enable account switch.
    @Default(false) bool canSwitch,
    @Default(true) bool canQuickLogin,
    @Default(true) bool isActivated,
    @Default(false) bool isSupervisor,
    String? birthday,
    String? phoneNumber,

    /// Average time in minutes.
    int? aveTime,
    String? nationality,
    String? imgUrl,
    bool? isSpecialist,

  }) = _User;

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);
}
