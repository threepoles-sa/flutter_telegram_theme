// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthSettingsImpl _$$AuthSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AuthSettingsImpl(
      quickLoginUserPhoneNumber: json['quickLoginUserPhoneNumber'] as String?,
      isQuickLoginOwner: json['isQuickLoginOwner'] as bool? ?? false,
      activeUserId: json['activeUserId'] as String?,
      activeSalonId: json['activeSalonId'] as String?,
      isSwitchUserEnable: json['isSwitchUserEnable'] as bool? ?? false,
      loggedUserData: (json['loggedUserData'] as Map<String, dynamic>?)?.map(
            (String k, e) =>
                MapEntry(k, UserToken.fromJson(e as Map<String, dynamic>)),
          ) ??
          const <String, UserToken>{},
    );

Map<String, dynamic> _$$AuthSettingsImplToJson(_$AuthSettingsImpl instance) =>
    <String, dynamic>{
      'quickLoginUserPhoneNumber': instance.quickLoginUserPhoneNumber,
      'isQuickLoginOwner': instance.isQuickLoginOwner,
      'activeUserId': instance.activeUserId,
      'activeSalonId': instance.activeSalonId,
      'isSwitchUserEnable': instance.isSwitchUserEnable,
      'loggedUserData': instance.loggedUserData,
    };
