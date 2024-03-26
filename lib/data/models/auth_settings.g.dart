// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthSettingsImpl _$$AuthSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AuthSettingsImpl(
      loggedUserData: (json['loggedUserData'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, UserToken.fromJson(e as Map<String, dynamic>)),
          ) ??
          const <String, UserToken>{},
      quickLoginUserId: json['quickLoginUserId'] as String?,
      activeUserId: json['activeUserId'] as String?,
      activeSalonId: json['activeSalonId'] as String?,
      isSwitchUserEnable: json['isSwitchUserEnable'] as bool? ?? false,
    );

Map<String, dynamic> _$$AuthSettingsImplToJson(_$AuthSettingsImpl instance) =>
    <String, dynamic>{
      'loggedUserData': instance.loggedUserData,
      'quickLoginUserId': instance.quickLoginUserId,
      'activeUserId': instance.activeUserId,
      'activeSalonId': instance.activeSalonId,
      'isSwitchUserEnable': instance.isSwitchUserEnable,
    };
