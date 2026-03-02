// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../campaign/campaign_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CampaignProfile {

 bool get enabled; CampaignType get type; Duration get remainingTime; Duration get totalDuration;
/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignProfileCopyWith<CampaignProfile> get copyWith => _$CampaignProfileCopyWithImpl<CampaignProfile>(this as CampaignProfile, _$identity);

  /// Serializes this CampaignProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignProfile&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.remainingTime, remainingTime) || other.remainingTime == remainingTime)&&(identical(other.totalDuration, totalDuration) || other.totalDuration == totalDuration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,type,remainingTime,totalDuration);

@override
String toString() {
  return 'CampaignProfile(enabled: $enabled, type: $type, remainingTime: $remainingTime, totalDuration: $totalDuration)';
}


}

/// @nodoc
abstract mixin class $CampaignProfileCopyWith<$Res>  {
  factory $CampaignProfileCopyWith(CampaignProfile value, $Res Function(CampaignProfile) _then) = _$CampaignProfileCopyWithImpl;
@useResult
$Res call({
 bool enabled, CampaignType type, Duration remainingTime, Duration totalDuration
});




}
/// @nodoc
class _$CampaignProfileCopyWithImpl<$Res>
    implements $CampaignProfileCopyWith<$Res> {
  _$CampaignProfileCopyWithImpl(this._self, this._then);

  final CampaignProfile _self;
  final $Res Function(CampaignProfile) _then;

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? type = null,Object? remainingTime = null,Object? totalDuration = null,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CampaignType,remainingTime: null == remainingTime ? _self.remainingTime : remainingTime // ignore: cast_nullable_to_non_nullable
as Duration,totalDuration: null == totalDuration ? _self.totalDuration : totalDuration // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignProfile].
extension CampaignProfilePatterns on CampaignProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignProfile value)  $default,){
final _that = this;
switch (_that) {
case _CampaignProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignProfile value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration)  $default,) {final _that = this;
switch (_that) {
case _CampaignProfile():
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration)?  $default,) {final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignProfile implements CampaignProfile {
  const _CampaignProfile({required this.enabled, required this.type, required this.remainingTime, required this.totalDuration});
  factory _CampaignProfile.fromJson(Map<String, dynamic> json) => _$CampaignProfileFromJson(json);

@override final  bool enabled;
@override final  CampaignType type;
@override final  Duration remainingTime;
@override final  Duration totalDuration;

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignProfileCopyWith<_CampaignProfile> get copyWith => __$CampaignProfileCopyWithImpl<_CampaignProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignProfile&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.remainingTime, remainingTime) || other.remainingTime == remainingTime)&&(identical(other.totalDuration, totalDuration) || other.totalDuration == totalDuration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,type,remainingTime,totalDuration);

@override
String toString() {
  return 'CampaignProfile(enabled: $enabled, type: $type, remainingTime: $remainingTime, totalDuration: $totalDuration)';
}


}

/// @nodoc
abstract mixin class _$CampaignProfileCopyWith<$Res> implements $CampaignProfileCopyWith<$Res> {
  factory _$CampaignProfileCopyWith(_CampaignProfile value, $Res Function(_CampaignProfile) _then) = __$CampaignProfileCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, CampaignType type, Duration remainingTime, Duration totalDuration
});




}
/// @nodoc
class __$CampaignProfileCopyWithImpl<$Res>
    implements _$CampaignProfileCopyWith<$Res> {
  __$CampaignProfileCopyWithImpl(this._self, this._then);

  final _CampaignProfile _self;
  final $Res Function(_CampaignProfile) _then;

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? type = null,Object? remainingTime = null,Object? totalDuration = null,}) {
  return _then(_CampaignProfile(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CampaignType,remainingTime: null == remainingTime ? _self.remainingTime : remainingTime // ignore: cast_nullable_to_non_nullable
as Duration,totalDuration: null == totalDuration ? _self.totalDuration : totalDuration // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
