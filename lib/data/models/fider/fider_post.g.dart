// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fider_post.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FiderPost _$FiderPostFromJson(Map<String, dynamic> json) => _FiderPost(
  id: (json['id'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  title: json['title'] as String,
  slug: json['slug'] as String,
  description: json['description'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  user: FiderUser.fromJson(json['user'] as Map<String, dynamic>),
  hasVoted: json['hasVoted'] as bool,
  votesCount: (json['votesCount'] as num).toInt(),
  commentsCount: (json['commentsCount'] as num).toInt(),
  status: json['status'] as String,
  response: json['response'] == null
      ? null
      : FiderPostResponse.fromJson(json['response'] as Map<String, dynamic>),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$FiderPostToJson(_FiderPost instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'title': instance.title,
      'slug': instance.slug,
      'description': instance.description,
      'createdAt': instance.createdAt.toIso8601String(),
      'user': instance.user,
      'hasVoted': instance.hasVoted,
      'votesCount': instance.votesCount,
      'commentsCount': instance.commentsCount,
      'status': instance.status,
      'response': instance.response,
      'tags': instance.tags,
    };

_FiderPostResponse _$FiderPostResponseFromJson(Map<String, dynamic> json) =>
    _FiderPostResponse(
      text: json['text'] as String,
      respondedAt: DateTime.parse(json['respondedAt'] as String),
      user: FiderUser.fromJson(json['user'] as Map<String, dynamic>),
      original: (json['original'] as num?)?.toInt(),
    );

Map<String, dynamic> _$FiderPostResponseToJson(_FiderPostResponse instance) =>
    <String, dynamic>{
      'text': instance.text,
      'respondedAt': instance.respondedAt.toIso8601String(),
      'user': instance.user,
      'original': instance.original,
    };
