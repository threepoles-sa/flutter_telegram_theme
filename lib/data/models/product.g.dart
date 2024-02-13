// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductImpl _$$ProductImplFromJson(Map<String, dynamic> json) =>
    _$ProductImpl(
      arName: json['arName'] as String,
      enName: json['enName'] as String,
      description: json['description'] as String,
      cost: (json['cost'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      quantity: json['quantity'] as int,
      category: json['category'] as String?,
    );

Map<String, dynamic> _$$ProductImplToJson(_$ProductImpl instance) =>
    <String, dynamic>{
      'arName': instance.arName,
      'enName': instance.enName,
      'description': instance.description,
      'cost': instance.cost,
      'totalCost': instance.totalCost,
      'quantity': instance.quantity,
      'category': instance.category,
    };
