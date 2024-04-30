// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incentive.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IncentiveImpl _$$IncentiveImplFromJson(Map<String, dynamic> json) =>
    _$IncentiveImpl(
      specialistId: json['specialistId'] as String,
      amount: (json['amount'] as num).toDouble(),
      createdTime: DateTime.parse(json['createdTime'] as String),
      exchangeDate: DateTime.parse(json['exchangeDate'] as String),
      isIncentive: json['isIncentive'] as bool,
      id: json['id'] as String?,
      note: json['note'] as String?,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
    );

Map<String, dynamic> _$$IncentiveImplToJson(_$IncentiveImpl instance) =>
    <String, dynamic>{
      'specialistId': instance.specialistId,
      'amount': instance.amount,
      'createdTime': instance.createdTime.toIso8601String(),
      'exchangeDate': instance.exchangeDate.toIso8601String(),
      'isIncentive': instance.isIncentive,
      'id': instance.id,
      'note': instance.note,
      'deletedAt': instance.deletedAt?.toIso8601String(),
    };
