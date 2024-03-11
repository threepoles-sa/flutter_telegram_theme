// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserImpl _$$UserImplFromJson(Map<String, dynamic> json) => _$UserImpl(
      name: json['name'] as String,
      id: json['id'] as String?,
      email: json['email'] as String?,
      hasPassword: json['hasPassword'] as bool? ?? false,
      isActivated: json['isActivated'] as bool? ?? true,
      canQuickLogin: json['canQuickLogin'] as bool? ?? true,
      role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ??
          UserRole.specialist,
      birthday: json['birthday'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      aveTime: json['aveTime'] as int? ?? 0,
      nationality: json['nationality'] as String?,
      imgUrl: json['imgUrl'] as String?,
      token: json['token'] as String?,
    );

Map<String, dynamic> _$$UserImplToJson(_$UserImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'id': instance.id,
      'email': instance.email,
      'hasPassword': instance.hasPassword,
      'isActivated': instance.isActivated,
      'canQuickLogin': instance.canQuickLogin,
      'role': _$UserRoleEnumMap[instance.role]!,
      'birthday': instance.birthday,
      'phoneNumber': instance.phoneNumber,
      'aveTime': instance.aveTime,
      'nationality': instance.nationality,
      'imgUrl': instance.imgUrl,
      'token': instance.token,
    };

const _$UserRoleEnumMap = {
  UserRole.specialist: 'specialist',
  UserRole.supervisor: 'supervisor',
  UserRole.admin: 'admin',
};
