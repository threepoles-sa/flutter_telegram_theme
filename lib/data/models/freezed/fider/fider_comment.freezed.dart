// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../fider/fider_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FiderComment {

 int get id; String get content; DateTime get createdAt; FiderUser get user; DateTime? get editedAt; FiderUser? get editedBy;
/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderCommentCopyWith<FiderComment> get copyWith => _$FiderCommentCopyWithImpl<FiderComment>(this as FiderComment, _$identity);

  /// Serializes this FiderComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderComment&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt)&&(identical(other.editedBy, editedBy) || other.editedBy == editedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,content,createdAt,user,editedAt,editedBy);

@override
String toString() {
  return 'FiderComment(id: $id, content: $content, createdAt: $createdAt, user: $user, editedAt: $editedAt, editedBy: $editedBy)';
}


}

/// @nodoc
abstract mixin class $FiderCommentCopyWith<$Res>  {
  factory $FiderCommentCopyWith(FiderComment value, $Res Function(FiderComment) _then) = _$FiderCommentCopyWithImpl;
@useResult
$Res call({
 int id, String content, DateTime createdAt, FiderUser user, DateTime? editedAt, FiderUser? editedBy
});


$FiderUserCopyWith<$Res> get user;$FiderUserCopyWith<$Res>? get editedBy;

}
/// @nodoc
class _$FiderCommentCopyWithImpl<$Res>
    implements $FiderCommentCopyWith<$Res> {
  _$FiderCommentCopyWithImpl(this._self, this._then);

  final FiderComment _self;
  final $Res Function(FiderComment) _then;

/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? content = null,Object? createdAt = null,Object? user = null,Object? editedAt = freezed,Object? editedBy = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,editedBy: freezed == editedBy ? _self.editedBy : editedBy // ignore: cast_nullable_to_non_nullable
as FiderUser?,
  ));
}
/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res>? get editedBy {
    if (_self.editedBy == null) {
    return null;
  }

  return $FiderUserCopyWith<$Res>(_self.editedBy!, (value) {
    return _then(_self.copyWith(editedBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [FiderComment].
extension FiderCommentPatterns on FiderComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderComment value)  $default,){
final _that = this;
switch (_that) {
case _FiderComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderComment value)?  $default,){
final _that = this;
switch (_that) {
case _FiderComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String content,  DateTime createdAt,  FiderUser user,  DateTime? editedAt,  FiderUser? editedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderComment() when $default != null:
return $default(_that.id,_that.content,_that.createdAt,_that.user,_that.editedAt,_that.editedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String content,  DateTime createdAt,  FiderUser user,  DateTime? editedAt,  FiderUser? editedBy)  $default,) {final _that = this;
switch (_that) {
case _FiderComment():
return $default(_that.id,_that.content,_that.createdAt,_that.user,_that.editedAt,_that.editedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String content,  DateTime createdAt,  FiderUser user,  DateTime? editedAt,  FiderUser? editedBy)?  $default,) {final _that = this;
switch (_that) {
case _FiderComment() when $default != null:
return $default(_that.id,_that.content,_that.createdAt,_that.user,_that.editedAt,_that.editedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderComment implements FiderComment {
  const _FiderComment({required this.id, required this.content, required this.createdAt, required this.user, this.editedAt, this.editedBy});
  factory _FiderComment.fromJson(Map<String, dynamic> json) => _$FiderCommentFromJson(json);

@override final  int id;
@override final  String content;
@override final  DateTime createdAt;
@override final  FiderUser user;
@override final  DateTime? editedAt;
@override final  FiderUser? editedBy;

/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderCommentCopyWith<_FiderComment> get copyWith => __$FiderCommentCopyWithImpl<_FiderComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderCommentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderComment&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt)&&(identical(other.editedBy, editedBy) || other.editedBy == editedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,content,createdAt,user,editedAt,editedBy);

@override
String toString() {
  return 'FiderComment(id: $id, content: $content, createdAt: $createdAt, user: $user, editedAt: $editedAt, editedBy: $editedBy)';
}


}

/// @nodoc
abstract mixin class _$FiderCommentCopyWith<$Res> implements $FiderCommentCopyWith<$Res> {
  factory _$FiderCommentCopyWith(_FiderComment value, $Res Function(_FiderComment) _then) = __$FiderCommentCopyWithImpl;
@override @useResult
$Res call({
 int id, String content, DateTime createdAt, FiderUser user, DateTime? editedAt, FiderUser? editedBy
});


@override $FiderUserCopyWith<$Res> get user;@override $FiderUserCopyWith<$Res>? get editedBy;

}
/// @nodoc
class __$FiderCommentCopyWithImpl<$Res>
    implements _$FiderCommentCopyWith<$Res> {
  __$FiderCommentCopyWithImpl(this._self, this._then);

  final _FiderComment _self;
  final $Res Function(_FiderComment) _then;

/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? content = null,Object? createdAt = null,Object? user = null,Object? editedAt = freezed,Object? editedBy = freezed,}) {
  return _then(_FiderComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,editedBy: freezed == editedBy ? _self.editedBy : editedBy // ignore: cast_nullable_to_non_nullable
as FiderUser?,
  ));
}

/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of FiderComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res>? get editedBy {
    if (_self.editedBy == null) {
    return null;
  }

  return $FiderUserCopyWith<$Res>(_self.editedBy!, (value) {
    return _then(_self.copyWith(editedBy: value));
  });
}
}

// dart format on
