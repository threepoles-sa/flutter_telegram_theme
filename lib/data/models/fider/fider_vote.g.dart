// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fider_vote.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FiderVote _$FiderVoteFromJson(Map<String, dynamic> json) => _FiderVote(
  createdAt: DateTime.parse(json['createdAt'] as String),
  user: FiderUser.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FiderVoteToJson(_FiderVote instance) =>
    <String, dynamic>{
      'createdAt': instance.createdAt.toIso8601String(),
      'user': instance.user,
    };
