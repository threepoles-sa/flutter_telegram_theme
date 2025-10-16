import 'package:freezed_annotation/freezed_annotation.dart';

part '../freezed/fider/fider_user.freezed.dart';
part 'fider_user.g.dart';

/// Fider User model
/// Documentation: https://docs.fider.io/api/users
@freezed
abstract class FiderUser with _$FiderUser {
  const factory FiderUser({
    required int id,
    required String name,
    String? email,
    required String role,
  }) = _FiderUser;

  factory FiderUser.fromJson(Map<String, dynamic> json) =>
      _$FiderUserFromJson(json);
}
