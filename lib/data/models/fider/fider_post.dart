import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';

part '../freezed/fider/fider_post.freezed.dart';
part 'fider_post.g.dart';

/// Fider Post model
/// Documentation: https://docs.fider.io/api/posts
@freezed
abstract class FiderPost with _$FiderPost {
  const factory FiderPost({
    required int id,
    required int number,
    required String title,
    required String slug,
    required String description,
    required DateTime createdAt,
    required FiderUser user,
    required bool hasVoted,
    required int votesCount,
    required int commentsCount,
    required String status,
    FiderPostResponse? response,
    @Default(<String>[]) List<String> tags,
  }) = _FiderPost;

  factory FiderPost.fromJson(Map<String, dynamic> json) =>
      _$FiderPostFromJson(json);
}

/// Post response from staff (for completed, declined, planned, etc.)
@freezed
abstract class FiderPostResponse with _$FiderPostResponse {
  const factory FiderPostResponse({
    required String text,
    required DateTime respondedAt,
    required FiderUser user,
    int? original,
  }) = _FiderPostResponse;

  factory FiderPostResponse.fromJson(Map<String, dynamic> json) =>
      _$FiderPostResponseFromJson(json);
}
