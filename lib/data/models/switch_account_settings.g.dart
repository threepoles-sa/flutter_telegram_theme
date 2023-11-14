// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'switch_account_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SwitchAccountSettingsImpl _$$SwitchAccountSettingsImplFromJson(
        Map<String, dynamic> json) =>
    _$SwitchAccountSettingsImpl(
      mainAccountId: json['mainAccountId'] as String,
      isMainAccountSpecialist: json['isMainAccountSpecialist'] as bool,
      switchedAccountId: json['switchedAccountId'] as String?,
    );

Map<String, dynamic> _$$SwitchAccountSettingsImplToJson(
        _$SwitchAccountSettingsImpl instance) =>
    <String, dynamic>{
      'mainAccountId': instance.mainAccountId,
      'isMainAccountSpecialist': instance.isMainAccountSpecialist,
      'switchedAccountId': instance.switchedAccountId,
    };
