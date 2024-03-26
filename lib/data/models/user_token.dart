import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/extensions/string_extension.dart';

part 'freezed/user_token.freezed.dart';
part 'user_token.g.dart';

@freezed
class UserToken with _$UserToken {
  const factory UserToken({
    required String token,
    required bool isAbleToRefresh,
  }) = _UserToken;

  const UserToken._();

  factory UserToken.fromJson(Map<String, dynamic> json) =>
      _$UserTokenFromJson(json);

  /// Is data blank.
  bool get isBlank => token.isBlank;
}
