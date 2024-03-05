import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/user.freezed.dart';

part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String name,
    String? id,
    String? email,
    @Default(false) bool hasPassword,
    @Default(true) bool isSpecialist,
    @Default(true) bool isActivated,
    @Default(false) bool isSupervisor,
    @Default(true) bool canQuickLogin,
    String? birthday,
    String? phoneNumber,

    /// Average time in minutes.
    @Default(0) int aveTime,
    String? nationality,
    String? imgUrl,

    /// Token
    String? token,
  }) = _User;

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);

  factory User.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> userAttributes = map['attributes'];

    return User(
      id: map['id'].toString(),
      isSpecialist: userAttributes['role'] == 'specialist',
      isActivated: userAttributes['is_activated'] ?? true,
      isSupervisor: userAttributes['is_supervisor'] ?? false,
      name: userAttributes['name'],
      phoneNumber: userAttributes['phone'],
      imgUrl: userAttributes['image_url'],
      email: userAttributes['email'],
      nationality: userAttributes['nationality'],
      aveTime: int.tryParse(userAttributes['ave_time'] ?? '0') ?? 0,
      hasPassword: userAttributes['has_password'] ?? false,
    );
  }
}
