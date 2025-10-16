import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';

part '../freezed/fider/fider_comment.freezed.dart';
part 'fider_comment.g.dart';

/// Fider Comment model
/// Documentation: https://docs.fider.io/api/comments
@freezed
abstract class FiderComment with _$FiderComment {
  const factory FiderComment({
    required int id,
    required String content,
    required DateTime createdAt,
    required FiderUser user,
    DateTime? editedAt,
    FiderUser? editedBy,
  }) = _FiderComment;

  factory FiderComment.fromJson(Map<String, dynamic> json) =>
      _$FiderCommentFromJson(json);
}
