import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

part 'freezed/user_token.freezed.dart';
part 'user_token.g.dart';

@freezed
class UserToken with _$UserToken {
  const factory UserToken({
    required String token,
    required bool isAbleToRefresh,
    required DateTime lastUpdated,
  }) = _UserToken;

  const UserToken._();

  factory UserToken.fromJson(Map<String, dynamic> json) =>
      _$UserTokenFromJson(json);

  /// Is data blank.
  bool get isBlank => token.isBlank;

  /// Check if the token is expired.
  /// Is should to be refresh daily.
  /// The token is expired if the last updated is not today.
  bool get isExpired => !lastUpdated.isInSameDayMonthAndYear(DateTime.now());
}
