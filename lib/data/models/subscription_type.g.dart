// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SubscriptionTypeImpl _$$SubscriptionTypeImplFromJson(
        Map<String, dynamic> json) =>
    _$SubscriptionTypeImpl(
      id: json['id'] as String,
      duration: (json['duration'] as num).toInt(),
      isActive: json['isActive'] as bool,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$SubscriptionTypeImplToJson(
        _$SubscriptionTypeImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'duration': instance.duration,
      'isActive': instance.isActive,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
