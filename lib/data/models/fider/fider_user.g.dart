// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fider_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FiderUser _$FiderUserFromJson(Map<String, dynamic> json) => _FiderUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String?,
  role: json['role'] as String,
);

Map<String, dynamic> _$FiderUserToJson(_FiderUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'role': instance.role,
    };
