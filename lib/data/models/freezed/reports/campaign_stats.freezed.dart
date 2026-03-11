// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../reports/campaign_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CampaignStats {

@JsonKey(name: 'customer_visits') int get visitsCount;@JsonKey(name: 'campaign_orders_count') int get bookingsCount;@JsonKey(name: 'campaign_orders_total_amount') double get revenueTotal;
/// Create a copy of CampaignStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignStatsCopyWith<CampaignStats> get copyWith => _$CampaignStatsCopyWithImpl<CampaignStats>(this as CampaignStats, _$identity);

  /// Serializes this CampaignStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignStats&&(identical(other.visitsCount, visitsCount) || other.visitsCount == visitsCount)&&(identical(other.bookingsCount, bookingsCount) || other.bookingsCount == bookingsCount)&&(identical(other.revenueTotal, revenueTotal) || other.revenueTotal == revenueTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,visitsCount,bookingsCount,revenueTotal);

@override
String toString() {
  return 'CampaignStats(visitsCount: $visitsCount, bookingsCount: $bookingsCount, revenueTotal: $revenueTotal)';
}


}

/// @nodoc
abstract mixin class $CampaignStatsCopyWith<$Res>  {
  factory $CampaignStatsCopyWith(CampaignStats value, $Res Function(CampaignStats) _then) = _$CampaignStatsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'customer_visits') int visitsCount,@JsonKey(name: 'campaign_orders_count') int bookingsCount,@JsonKey(name: 'campaign_orders_total_amount') double revenueTotal
});




}
/// @nodoc
class _$CampaignStatsCopyWithImpl<$Res>
    implements $CampaignStatsCopyWith<$Res> {
  _$CampaignStatsCopyWithImpl(this._self, this._then);

  final CampaignStats _self;
  final $Res Function(CampaignStats) _then;

/// Create a copy of CampaignStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? visitsCount = null,Object? bookingsCount = null,Object? revenueTotal = null,}) {
  return _then(_self.copyWith(
visitsCount: null == visitsCount ? _self.visitsCount : visitsCount // ignore: cast_nullable_to_non_nullable
as int,bookingsCount: null == bookingsCount ? _self.bookingsCount : bookingsCount // ignore: cast_nullable_to_non_nullable
as int,revenueTotal: null == revenueTotal ? _self.revenueTotal : revenueTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignStats].
extension CampaignStatsPatterns on CampaignStats {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignStats() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignStats value)  $default,){
final _that = this;
switch (_that) {
case _CampaignStats():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignStats value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignStats() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'customer_visits')  int visitsCount, @JsonKey(name: 'campaign_orders_count')  int bookingsCount, @JsonKey(name: 'campaign_orders_total_amount')  double revenueTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignStats() when $default != null:
return $default(_that.visitsCount,_that.bookingsCount,_that.revenueTotal);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'customer_visits')  int visitsCount, @JsonKey(name: 'campaign_orders_count')  int bookingsCount, @JsonKey(name: 'campaign_orders_total_amount')  double revenueTotal)  $default,) {final _that = this;
switch (_that) {
case _CampaignStats():
return $default(_that.visitsCount,_that.bookingsCount,_that.revenueTotal);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'customer_visits')  int visitsCount, @JsonKey(name: 'campaign_orders_count')  int bookingsCount, @JsonKey(name: 'campaign_orders_total_amount')  double revenueTotal)?  $default,) {final _that = this;
switch (_that) {
case _CampaignStats() when $default != null:
return $default(_that.visitsCount,_that.bookingsCount,_that.revenueTotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignStats implements CampaignStats {
  const _CampaignStats({@JsonKey(name: 'customer_visits') required this.visitsCount, @JsonKey(name: 'campaign_orders_count') required this.bookingsCount, @JsonKey(name: 'campaign_orders_total_amount') required this.revenueTotal});
  factory _CampaignStats.fromJson(Map<String, dynamic> json) => _$CampaignStatsFromJson(json);

@override@JsonKey(name: 'customer_visits') final  int visitsCount;
@override@JsonKey(name: 'campaign_orders_count') final  int bookingsCount;
@override@JsonKey(name: 'campaign_orders_total_amount') final  double revenueTotal;

/// Create a copy of CampaignStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignStatsCopyWith<_CampaignStats> get copyWith => __$CampaignStatsCopyWithImpl<_CampaignStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignStats&&(identical(other.visitsCount, visitsCount) || other.visitsCount == visitsCount)&&(identical(other.bookingsCount, bookingsCount) || other.bookingsCount == bookingsCount)&&(identical(other.revenueTotal, revenueTotal) || other.revenueTotal == revenueTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,visitsCount,bookingsCount,revenueTotal);

@override
String toString() {
  return 'CampaignStats(visitsCount: $visitsCount, bookingsCount: $bookingsCount, revenueTotal: $revenueTotal)';
}


}

/// @nodoc
abstract mixin class _$CampaignStatsCopyWith<$Res> implements $CampaignStatsCopyWith<$Res> {
  factory _$CampaignStatsCopyWith(_CampaignStats value, $Res Function(_CampaignStats) _then) = __$CampaignStatsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'customer_visits') int visitsCount,@JsonKey(name: 'campaign_orders_count') int bookingsCount,@JsonKey(name: 'campaign_orders_total_amount') double revenueTotal
});




}
/// @nodoc
class __$CampaignStatsCopyWithImpl<$Res>
    implements _$CampaignStatsCopyWith<$Res> {
  __$CampaignStatsCopyWithImpl(this._self, this._then);

  final _CampaignStats _self;
  final $Res Function(_CampaignStats) _then;

/// Create a copy of CampaignStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? visitsCount = null,Object? bookingsCount = null,Object? revenueTotal = null,}) {
  return _then(_CampaignStats(
visitsCount: null == visitsCount ? _self.visitsCount : visitsCount // ignore: cast_nullable_to_non_nullable
as int,bookingsCount: null == bookingsCount ? _self.bookingsCount : bookingsCount // ignore: cast_nullable_to_non_nullable
as int,revenueTotal: null == revenueTotal ? _self.revenueTotal : revenueTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
