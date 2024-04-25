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
      cancelledDate: json['cancelledDate'] == null
          ? null
          : DateTime.parse(json['cancelledDate'] as String),
      isCancelled: json['isCancelled'] as bool? ?? false,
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
      'cancelledDate': instance.cancelledDate?.toIso8601String(),
      'isCancelled': instance.isCancelled,
    };
