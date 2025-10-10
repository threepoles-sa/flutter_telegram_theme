// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fider_comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FiderComment _$FiderCommentFromJson(Map<String, dynamic> json) =>
    _FiderComment(
      id: (json['id'] as num).toInt(),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: FiderUser.fromJson(json['user'] as Map<String, dynamic>),
      editedAt: json['editedAt'] == null
          ? null
          : DateTime.parse(json['editedAt'] as String),
      editedBy: json['editedBy'] == null
          ? null
          : FiderUser.fromJson(json['editedBy'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FiderCommentToJson(_FiderComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'content': instance.content,
      'createdAt': instance.createdAt.toIso8601String(),
      'user': instance.user,
      'editedAt': instance.editedAt?.toIso8601String(),
      'editedBy': instance.editedBy,
    };
