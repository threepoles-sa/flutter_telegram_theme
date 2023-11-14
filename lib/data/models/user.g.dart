// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserImpl _$$UserImplFromJson(Map<String, dynamic> json) => _$UserImpl(
      id: json['id'] as String?,
      birthday: json['birthday'] as String?,
      name: json['name'] as String?,
      favoriteSalons: (json['favoriteSalons'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      phoneNumber: json['phoneNumber'] as String?,
    );

Map<String, dynamic> _$$UserImplToJson(_$UserImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'birthday': instance.birthday,
      'name': instance.name,
      'favoriteSalons': instance.favoriteSalons,
      'phoneNumber': instance.phoneNumber,
    };
