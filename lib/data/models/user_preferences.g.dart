// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserPreferencesImpl _$$UserPreferencesImplFromJson(
        Map<String, dynamic> json) =>
    _$UserPreferencesImpl(
      language: json['language'] as String? ?? 'ar',
      dateFormat: json['dateFormat'] as String? ?? kDefaultDateTimeFormat,
      timeFormat: json['timeFormat'] as String? ?? kDefaultTimeFormat,
    );

Map<String, dynamic> _$$UserPreferencesImplToJson(
        _$UserPreferencesImpl instance) =>
    <String, dynamic>{
      'language': instance.language,
      'dateFormat': instance.dateFormat,
      'timeFormat': instance.timeFormat,
    };
