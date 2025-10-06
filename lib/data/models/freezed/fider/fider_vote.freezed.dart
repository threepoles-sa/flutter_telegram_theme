// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../fider/fider_vote.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FiderVote {

 DateTime get createdAt; FiderUser get user;
/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderVoteCopyWith<FiderVote> get copyWith => _$FiderVoteCopyWithImpl<FiderVote>(this as FiderVote, _$identity);

  /// Serializes this FiderVote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderVote&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,createdAt,user);

@override
String toString() {
  return 'FiderVote(createdAt: $createdAt, user: $user)';
}


}

/// @nodoc
abstract mixin class $FiderVoteCopyWith<$Res>  {
  factory $FiderVoteCopyWith(FiderVote value, $Res Function(FiderVote) _then) = _$FiderVoteCopyWithImpl;
@useResult
$Res call({
 DateTime createdAt, FiderUser user
});


$FiderUserCopyWith<$Res> get user;

}
/// @nodoc
class _$FiderVoteCopyWithImpl<$Res>
    implements $FiderVoteCopyWith<$Res> {
  _$FiderVoteCopyWithImpl(this._self, this._then);

  final FiderVote _self;
  final $Res Function(FiderVote) _then;

/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdAt = null,Object? user = null,}) {
  return _then(_self.copyWith(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,
  ));
}
/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [FiderVote].
extension FiderVotePatterns on FiderVote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderVote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderVote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderVote value)  $default,){
final _that = this;
switch (_that) {
case _FiderVote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderVote value)?  $default,){
final _that = this;
switch (_that) {
case _FiderVote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime createdAt,  FiderUser user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderVote() when $default != null:
return $default(_that.createdAt,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime createdAt,  FiderUser user)  $default,) {final _that = this;
switch (_that) {
case _FiderVote():
return $default(_that.createdAt,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime createdAt,  FiderUser user)?  $default,) {final _that = this;
switch (_that) {
case _FiderVote() when $default != null:
return $default(_that.createdAt,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderVote implements FiderVote {
  const _FiderVote({required this.createdAt, required this.user});
  factory _FiderVote.fromJson(Map<String, dynamic> json) => _$FiderVoteFromJson(json);

@override final  DateTime createdAt;
@override final  FiderUser user;

/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderVoteCopyWith<_FiderVote> get copyWith => __$FiderVoteCopyWithImpl<_FiderVote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderVoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderVote&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,createdAt,user);

@override
String toString() {
  return 'FiderVote(createdAt: $createdAt, user: $user)';
}


}

/// @nodoc
abstract mixin class _$FiderVoteCopyWith<$Res> implements $FiderVoteCopyWith<$Res> {
  factory _$FiderVoteCopyWith(_FiderVote value, $Res Function(_FiderVote) _then) = __$FiderVoteCopyWithImpl;
@override @useResult
$Res call({
 DateTime createdAt, FiderUser user
});


@override $FiderUserCopyWith<$Res> get user;

}
/// @nodoc
class __$FiderVoteCopyWithImpl<$Res>
    implements _$FiderVoteCopyWith<$Res> {
  __$FiderVoteCopyWithImpl(this._self, this._then);

  final _FiderVote _self;
  final $Res Function(_FiderVote) _then;

/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdAt = null,Object? user = null,}) {
  return _then(_FiderVote(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,
  ));
}

/// Create a copy of FiderVote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
