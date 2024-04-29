// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductImpl _$$ProductImplFromJson(Map<String, dynamic> json) =>
    _$ProductImpl(
      name: json['name'] as String,
      cost: (json['cost'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      category: json['category'] as String?,
    );

Map<String, dynamic> _$$ProductImplToJson(_$ProductImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'cost': instance.cost,
      'totalCost': instance.totalCost,
      'quantity': instance.quantity,
      'category': instance.category,
    };
