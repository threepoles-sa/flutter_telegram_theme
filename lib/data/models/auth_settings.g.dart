// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthSettingsImpl _$$AuthSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AuthSettingsImpl(
      loggedUserData: (json['loggedUserData'] as Map<String, dynamic>?)?.map(
            (String k, e) => MapEntry(k, e as String),
          ) ??
          const <String, String>{},
      quickLoginUserId: json['quickLoginUserId'] as String?,
      activeUserId: json['activeUserId'] as String?,
    );

Map<String, dynamic> _$$AuthSettingsImplToJson(_$AuthSettingsImpl instance) =>
    <String, dynamic>{
      'loggedUserData': instance.loggedUserData,
      'quickLoginUserId': instance.quickLoginUserId,
      'activeUserId': instance.activeUserId,
    };
