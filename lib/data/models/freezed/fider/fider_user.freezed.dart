// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../fider/fider_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FiderUser {

 int get id; String get name; String? get email; String get role;
/// Create a copy of FiderUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderUserCopyWith<FiderUser> get copyWith => _$FiderUserCopyWithImpl<FiderUser>(this as FiderUser, _$identity);

  /// Serializes this FiderUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,email,role);

@override
String toString() {
  return 'FiderUser(id: $id, name: $name, email: $email, role: $role)';
}


}

/// @nodoc
abstract mixin class $FiderUserCopyWith<$Res>  {
  factory $FiderUserCopyWith(FiderUser value, $Res Function(FiderUser) _then) = _$FiderUserCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? email, String role
});




}
/// @nodoc
class _$FiderUserCopyWithImpl<$Res>
    implements $FiderUserCopyWith<$Res> {
  _$FiderUserCopyWithImpl(this._self, this._then);

  final FiderUser _self;
  final $Res Function(FiderUser) _then;

/// Create a copy of FiderUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = freezed,Object? role = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FiderUser].
extension FiderUserPatterns on FiderUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderUser value)  $default,){
final _that = this;
switch (_that) {
case _FiderUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderUser value)?  $default,){
final _that = this;
switch (_that) {
case _FiderUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? email,  String role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderUser() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? email,  String role)  $default,) {final _that = this;
switch (_that) {
case _FiderUser():
return $default(_that.id,_that.name,_that.email,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? email,  String role)?  $default,) {final _that = this;
switch (_that) {
case _FiderUser() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderUser implements FiderUser {
  const _FiderUser({required this.id, required this.name, this.email, required this.role});
  factory _FiderUser.fromJson(Map<String, dynamic> json) => _$FiderUserFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? email;
@override final  String role;

/// Create a copy of FiderUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderUserCopyWith<_FiderUser> get copyWith => __$FiderUserCopyWithImpl<_FiderUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,email,role);

@override
String toString() {
  return 'FiderUser(id: $id, name: $name, email: $email, role: $role)';
}


}

/// @nodoc
abstract mixin class _$FiderUserCopyWith<$Res> implements $FiderUserCopyWith<$Res> {
  factory _$FiderUserCopyWith(_FiderUser value, $Res Function(_FiderUser) _then) = __$FiderUserCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? email, String role
});




}
/// @nodoc
class __$FiderUserCopyWithImpl<$Res>
    implements _$FiderUserCopyWith<$Res> {
  __$FiderUserCopyWithImpl(this._self, this._then);

  final _FiderUser _self;
  final $Res Function(_FiderUser) _then;

/// Create a copy of FiderUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = freezed,Object? role = null,}) {
  return _then(_FiderUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
