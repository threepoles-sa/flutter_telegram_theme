// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../invitations/invitation_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InvitationRequest {

 String? get id; String? get code;/// Is the invitation sent by salon or user
 InvitationType get type; Salon? get salon; User? get user; InvitationStatus get status;
/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitationRequestCopyWith<InvitationRequest> get copyWith => _$InvitationRequestCopyWithImpl<InvitationRequest>(this as InvitationRequest, _$identity);

  /// Serializes this InvitationRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitationRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.salon, salon) || other.salon == salon)&&(identical(other.user, user) || other.user == user)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,type,salon,user,status);

@override
String toString() {
  return 'InvitationRequest(id: $id, code: $code, type: $type, salon: $salon, user: $user, status: $status)';
}


}

/// @nodoc
abstract mixin class $InvitationRequestCopyWith<$Res>  {
  factory $InvitationRequestCopyWith(InvitationRequest value, $Res Function(InvitationRequest) _then) = _$InvitationRequestCopyWithImpl;
@useResult
$Res call({
 String? id, String? code, InvitationType type, Salon? salon, User? user, InvitationStatus status
});


$SalonCopyWith<$Res>? get salon;$UserCopyWith<$Res>? get user;

}
/// @nodoc
class _$InvitationRequestCopyWithImpl<$Res>
    implements $InvitationRequestCopyWith<$Res> {
  _$InvitationRequestCopyWithImpl(this._self, this._then);

  final InvitationRequest _self;
  final $Res Function(InvitationRequest) _then;

/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? code = freezed,Object? type = null,Object? salon = freezed,Object? user = freezed,Object? status = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvitationType,salon: freezed == salon ? _self.salon : salon // ignore: cast_nullable_to_non_nullable
as Salon?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvitationStatus,
  ));
}
/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonCopyWith<$Res>? get salon {
    if (_self.salon == null) {
    return null;
  }

  return $SalonCopyWith<$Res>(_self.salon!, (value) {
    return _then(_self.copyWith(salon: value));
  });
}/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [InvitationRequest].
extension InvitationRequestPatterns on InvitationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvitationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvitationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvitationRequest value)  $default,){
final _that = this;
switch (_that) {
case _InvitationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvitationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _InvitationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? code,  InvitationType type,  Salon? salon,  User? user,  InvitationStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvitationRequest() when $default != null:
return $default(_that.id,_that.code,_that.type,_that.salon,_that.user,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? code,  InvitationType type,  Salon? salon,  User? user,  InvitationStatus status)  $default,) {final _that = this;
switch (_that) {
case _InvitationRequest():
return $default(_that.id,_that.code,_that.type,_that.salon,_that.user,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? code,  InvitationType type,  Salon? salon,  User? user,  InvitationStatus status)?  $default,) {final _that = this;
switch (_that) {
case _InvitationRequest() when $default != null:
return $default(_that.id,_that.code,_that.type,_that.salon,_that.user,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvitationRequest extends InvitationRequest {
  const _InvitationRequest({this.id, this.code, this.type = InvitationType.salonToUser, this.salon, this.user, this.status = InvitationStatus.pending}): super._();
  factory _InvitationRequest.fromJson(Map<String, dynamic> json) => _$InvitationRequestFromJson(json);

@override final  String? id;
@override final  String? code;
/// Is the invitation sent by salon or user
@override@JsonKey() final  InvitationType type;
@override final  Salon? salon;
@override final  User? user;
@override@JsonKey() final  InvitationStatus status;

/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvitationRequestCopyWith<_InvitationRequest> get copyWith => __$InvitationRequestCopyWithImpl<_InvitationRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvitationRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvitationRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.salon, salon) || other.salon == salon)&&(identical(other.user, user) || other.user == user)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,type,salon,user,status);

@override
String toString() {
  return 'InvitationRequest(id: $id, code: $code, type: $type, salon: $salon, user: $user, status: $status)';
}


}

/// @nodoc
abstract mixin class _$InvitationRequestCopyWith<$Res> implements $InvitationRequestCopyWith<$Res> {
  factory _$InvitationRequestCopyWith(_InvitationRequest value, $Res Function(_InvitationRequest) _then) = __$InvitationRequestCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? code, InvitationType type, Salon? salon, User? user, InvitationStatus status
});


@override $SalonCopyWith<$Res>? get salon;@override $UserCopyWith<$Res>? get user;

}
/// @nodoc
class __$InvitationRequestCopyWithImpl<$Res>
    implements _$InvitationRequestCopyWith<$Res> {
  __$InvitationRequestCopyWithImpl(this._self, this._then);

  final _InvitationRequest _self;
  final $Res Function(_InvitationRequest) _then;

/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? code = freezed,Object? type = null,Object? salon = freezed,Object? user = freezed,Object? status = null,}) {
  return _then(_InvitationRequest(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as InvitationType,salon: freezed == salon ? _self.salon : salon // ignore: cast_nullable_to_non_nullable
as Salon?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvitationStatus,
  ));
}

/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonCopyWith<$Res>? get salon {
    if (_self.salon == null) {
    return null;
  }

  return $SalonCopyWith<$Res>(_self.salon!, (value) {
    return _then(_self.copyWith(salon: value));
  });
}/// Create a copy of InvitationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
