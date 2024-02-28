// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserImpl _$$UserImplFromJson(Map<String, dynamic> json) => _$UserImpl(
      name: json['name'] as String,
      id: json['id'] as String?,
      salonId: json['salonId'] as String?,
      email: json['email'] as String?,
      hasPassword: json['hasPassword'] as bool? ?? false,
      isSpecialist: json['isSpecialist'] as bool? ?? true,
      isActivated: json['isActivated'] as bool? ?? true,
      isSupervisor: json['isSupervisor'] as bool? ?? false,
      canQuickLogin: json['canQuickLogin'] as bool? ?? true,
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
      'salonId': instance.salonId,
      'email': instance.email,
      'hasPassword': instance.hasPassword,
      'isSpecialist': instance.isSpecialist,
      'isActivated': instance.isActivated,
      'isSupervisor': instance.isSupervisor,
      'canQuickLogin': instance.canQuickLogin,
      'birthday': instance.birthday,
      'phoneNumber': instance.phoneNumber,
      'aveTime': instance.aveTime,
      'nationality': instance.nationality,
      'imgUrl': instance.imgUrl,
      'token': instance.token,
    };
