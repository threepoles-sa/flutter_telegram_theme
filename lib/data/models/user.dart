import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/user.freezed.dart';

part 'user.g.dart';

@freezed
class User with _$User {

  const factory User({
    String? id,
    String? birthday,
    String? name,
    List<String>? favoriteSalons,
    String? phoneNumber,
  }) = _User;

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);
}
