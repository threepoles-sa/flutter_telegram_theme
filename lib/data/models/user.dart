import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/user.freezed.dart';

part 'user.g.dart';

enum UserRole {
  specialist('specialist'),
  supervisor('admin'),
  admin('super-admin');

  bool get isSpecialist => this == UserRole.specialist;

  bool get isNotSpecialist => this != UserRole.specialist;

  bool get isSupervisor => this == UserRole.supervisor;

  bool get isAdmin => this == UserRole.admin;

  const UserRole(this.value);

  final String value;

  factory UserRole.from(String role) {
    switch (role) {
      case 'super-admin':
        return UserRole.admin;
      case 'admin':
        return UserRole.supervisor;
      case 'specialist':
        return UserRole.specialist;
      default:
        return UserRole.specialist;
    }
  }
}

@freezed
class User with _$User {
  const factory User({
    required String name,
    String? id,
    String? email,
    @Default(false) bool hasPassword,
    @Default(true) bool isActivated,
    @Default(UserRole.specialist) UserRole role,
    String? birthday,
    String? phoneNumber,

    /// Average time in minutes.
    @Default(0) int aveTime,
    String? nationality,
    String? imgUrl,

    /// Token
    String? token,
  }) = _User;

  const User._();

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);

  factory User.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> userAttributes = map['attributes'];

    return User(
      id: map['id'].toString(),
      role: UserRole.from(userAttributes['role']),
      isActivated: userAttributes['status'] == 'active',
      name: userAttributes['name'],
      phoneNumber: userAttributes['phone'],
      imgUrl: userAttributes['img'],
      email: userAttributes['email'],
      nationality: userAttributes['nationality'],
      aveTime: int.tryParse(userAttributes['avgTime'] ?? '0') ?? 0,
      hasPassword: userAttributes['has_password'] ?? false,
    );
  }

  /// Without user attributes map.
  factory User.fromAuthResponse(Map<String, dynamic> map) => User(
        id: map['id'].toString(),
        role: UserRole.from(map['role']),
        isActivated: map['status'] == 'active',
        name: map['name'],
        phoneNumber: map['phone'],
        imgUrl: map['img'],
        email: map['email'],
        nationality: map['nationality'],
        aveTime: int.tryParse(map['ave_time'] ?? '0') ?? 0,
        hasPassword: map['has_password'] ?? false,
      );

  String? getNationality(BuildContext context) =>
      Country.tryParse(nationality ?? 'null')?.getTranslatedName(
        context,
      );
}
