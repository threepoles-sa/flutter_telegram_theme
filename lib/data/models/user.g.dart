// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_User _$$_UserFromJson(Map<String, dynamic> json) => _$_User(
      id: json['id'] as String?,
      birthday: json['birthday'] as String?,
      name: json['name'] as String?,
      favoriteSalons: (json['favoriteSalons'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      phoneNumber: json['phoneNumber'] as String?,
    );

Map<String, dynamic> _$$_UserToJson(_$_User instance) => <String, dynamic>{
      'id': instance.id,
      'birthday': instance.birthday,
      'name': instance.name,
      'favoriteSalons': instance.favoriteSalons,
      'phoneNumber': instance.phoneNumber,
    };
