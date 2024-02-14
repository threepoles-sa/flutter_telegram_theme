// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthSettingsImpl _$$AuthSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AuthSettingsImpl(
      salonId: json['salonId'] as String,
      userId: json['userId'] as String,
      isUserSpecialist: json['isUserSpecialist'] as bool,
      switchedAccountId: json['switchedAccountId'] as String?,
      isMainAccountLogged: json['isMainAccountLogged'] as bool,
      isMainAccountSpecialist: json['isMainAccountSpecialist'] as bool,
      isOtherAccountsLogged: json['isOtherAccountsLogged'] as bool? ?? true,
      isQuickLoginEnable: json['isQuickLoginEnable'] as bool? ?? true,
    );

Map<String, dynamic> _$$AuthSettingsImplToJson(_$AuthSettingsImpl instance) =>
    <String, dynamic>{
      'salonId': instance.salonId,
      'userId': instance.userId,
      'isUserSpecialist': instance.isUserSpecialist,
      'switchedAccountId': instance.switchedAccountId,
      'isMainAccountLogged': instance.isMainAccountLogged,
      'isMainAccountSpecialist': instance.isMainAccountSpecialist,
      'isOtherAccountsLogged': instance.isOtherAccountsLogged,
      'isQuickLoginEnable': instance.isQuickLoginEnable,
    };
