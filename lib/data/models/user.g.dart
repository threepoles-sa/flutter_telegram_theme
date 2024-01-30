// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserImpl _$$UserImplFromJson(Map<String, dynamic> json) => _$UserImpl(
      name: json['name'] as String,
      id: json['id'] == null ? null : BigInt.parse(json['id'] as String),
      salonId: json['salonId'] == null
          ? null
          : BigInt.parse(json['salonId'] as String),
      email: json['email'] as String?,
      password: json['password'] as String?,
      isSpecialist: json['isSpecialist'] as bool? ?? true,
      isActivated: json['isActivated'] as bool? ?? true,
      isSupervisor: json['isSupervisor'] as bool? ?? false,
      canSwitch: json['canSwitch'] as bool? ?? false,
      canQuickLogin: json['canQuickLogin'] as bool? ?? true,
      birthday: json['birthday'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      aveTime: json['aveTime'] as int? ?? 0,
      nationality: json['nationality'] as String?,
      imgUrl: json['imgUrl'] as String?,
    );

Map<String, dynamic> _$$UserImplToJson(_$UserImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'id': instance.id?.toString(),
      'salonId': instance.salonId?.toString(),
      'email': instance.email,
      'password': instance.password,
      'isSpecialist': instance.isSpecialist,
      'isActivated': instance.isActivated,
      'isSupervisor': instance.isSupervisor,
      'canSwitch': instance.canSwitch,
      'canQuickLogin': instance.canQuickLogin,
      'birthday': instance.birthday,
      'phoneNumber': instance.phoneNumber,
      'aveTime': instance.aveTime,
      'nationality': instance.nationality,
      'imgUrl': instance.imgUrl,
    };
