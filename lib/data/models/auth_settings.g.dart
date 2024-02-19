// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthSettingsImpl _$$AuthSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AuthSettingsImpl(
      isMainAccountLogged: json['isMainAccountLogged'] as bool,
      isMainAccountSpecialist: json['isMainAccountSpecialist'] as bool,
      switchedAccountId: json['switchedAccountId'] as String?,
      salonId: json['salonId'] as String?,
      userId: json['userId'] as String?,
      isUserSpecialist: json['isUserSpecialist'] as bool? ?? true,
      quickLoginUserId: json['quickLoginUserId'] as String?,
      isOtherAccountsLogged: json['isOtherAccountsLogged'] as bool? ?? false,
      isQuickLoginEnable: json['isQuickLoginEnable'] as bool? ?? false,
    );

Map<String, dynamic> _$$AuthSettingsImplToJson(_$AuthSettingsImpl instance) =>
    <String, dynamic>{
      'isMainAccountLogged': instance.isMainAccountLogged,
      'isMainAccountSpecialist': instance.isMainAccountSpecialist,
      'switchedAccountId': instance.switchedAccountId,
      'salonId': instance.salonId,
      'userId': instance.userId,
      'isUserSpecialist': instance.isUserSpecialist,
      'quickLoginUserId': instance.quickLoginUserId,
      'isOtherAccountsLogged': instance.isOtherAccountsLogged,
      'isQuickLoginEnable': instance.isQuickLoginEnable,
    };
