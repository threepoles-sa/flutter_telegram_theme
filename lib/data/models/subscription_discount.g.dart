// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_discount.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_SubscriptionDiscount _$$_SubscriptionDiscountFromJson(
        Map<String, dynamic> json) =>
    _$_SubscriptionDiscount(
      discountCode: json['discountCode'] as String,
      type: json['type'] as String,
      freeDays: json['freeDays'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );

Map<String, dynamic> _$$_SubscriptionDiscountToJson(
        _$_SubscriptionDiscount instance) =>
    <String, dynamic>{
      'discountCode': instance.discountCode,
      'type': instance.type,
      'freeDays': instance.freeDays,
      'createdAt': instance.createdAt.toIso8601String(),
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
    };
