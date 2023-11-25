// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stage_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StageSettingsImpl _$$StageSettingsImplFromJson(Map<String, dynamic> json) =>
    _$StageSettingsImpl(
      countriesTax: (json['countriesTax'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toDouble()),
          ) ??
          const <String, double>{},
    );

Map<String, dynamic> _$$StageSettingsImplToJson(_$StageSettingsImpl instance) =>
    <String, dynamic>{
      'countriesTax': instance.countriesTax,
    };
