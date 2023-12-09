// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_login_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$QuickLoginSettingsImpl _$$QuickLoginSettingsImplFromJson(
        Map<String, dynamic> json) =>
    _$QuickLoginSettingsImpl(
      salonId: json['salonId'] as String,
      isUserSpecialist: json['isUserSpecialist'] as bool,
      isMainAccountLogged: json['isMainAccountLogged'] as bool,
      phoneNumber: json['phoneNumber'] as String?,
      specialistId: json['specialistId'] as String?,
      isOtherAccountsLogged: json['isOtherAccountsLogged'] as bool? ?? true,
      isQuickLoginEnable: json['isQuickLoginEnable'] as bool? ?? true,
    );

Map<String, dynamic> _$$QuickLoginSettingsImplToJson(
        _$QuickLoginSettingsImpl instance) =>
    <String, dynamic>{
      'salonId': instance.salonId,
      'isUserSpecialist': instance.isUserSpecialist,
      'isMainAccountLogged': instance.isMainAccountLogged,
      'phoneNumber': instance.phoneNumber,
      'specialistId': instance.specialistId,
      'isOtherAccountsLogged': instance.isOtherAccountsLogged,
      'isQuickLoginEnable': instance.isQuickLoginEnable,
    };
