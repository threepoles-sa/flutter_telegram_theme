import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';

part '../freezed/fider/fider_vote.freezed.dart';
part 'fider_vote.g.dart';

/// Fider Vote model
/// Documentation: https://docs.fider.io/api/votes
@freezed
abstract class FiderVote with _$FiderVote {
  const factory FiderVote({
    required DateTime createdAt,
    required FiderUser user,
  }) = _FiderVote;

  factory FiderVote.fromJson(Map<String, dynamic> json) =>
      _$FiderVoteFromJson(json);
}
