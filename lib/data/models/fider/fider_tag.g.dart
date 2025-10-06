// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fider_tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FiderTag _$FiderTagFromJson(Map<String, dynamic> json) => _FiderTag(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  slug: json['slug'] as String,
  color: json['color'] as String,
  isPublic: json['isPublic'] as bool,
);

Map<String, dynamic> _$FiderTagToJson(_FiderTag instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'slug': instance.slug,
  'color': instance.color,
  'isPublic': instance.isPublic,
};
