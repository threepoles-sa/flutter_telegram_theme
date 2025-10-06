// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../fider/fider_tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FiderTag {

 int get id; String get name; String get slug; String get color; bool get isPublic;
/// Create a copy of FiderTag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderTagCopyWith<FiderTag> get copyWith => _$FiderTagCopyWithImpl<FiderTag>(this as FiderTag, _$identity);

  /// Serializes this FiderTag to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderTag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.color, color) || other.color == color)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,color,isPublic);

@override
String toString() {
  return 'FiderTag(id: $id, name: $name, slug: $slug, color: $color, isPublic: $isPublic)';
}


}

/// @nodoc
abstract mixin class $FiderTagCopyWith<$Res>  {
  factory $FiderTagCopyWith(FiderTag value, $Res Function(FiderTag) _then) = _$FiderTagCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String color, bool isPublic
});




}
/// @nodoc
class _$FiderTagCopyWithImpl<$Res>
    implements $FiderTagCopyWith<$Res> {
  _$FiderTagCopyWithImpl(this._self, this._then);

  final FiderTag _self;
  final $Res Function(FiderTag) _then;

/// Create a copy of FiderTag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? color = null,Object? isPublic = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FiderTag].
extension FiderTagPatterns on FiderTag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderTag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderTag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderTag value)  $default,){
final _that = this;
switch (_that) {
case _FiderTag():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderTag value)?  $default,){
final _that = this;
switch (_that) {
case _FiderTag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String color,  bool isPublic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderTag() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.color,_that.isPublic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String color,  bool isPublic)  $default,) {final _that = this;
switch (_that) {
case _FiderTag():
return $default(_that.id,_that.name,_that.slug,_that.color,_that.isPublic);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String color,  bool isPublic)?  $default,) {final _that = this;
switch (_that) {
case _FiderTag() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.color,_that.isPublic);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderTag implements FiderTag {
  const _FiderTag({required this.id, required this.name, required this.slug, required this.color, required this.isPublic});
  factory _FiderTag.fromJson(Map<String, dynamic> json) => _$FiderTagFromJson(json);

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String color;
@override final  bool isPublic;

/// Create a copy of FiderTag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderTagCopyWith<_FiderTag> get copyWith => __$FiderTagCopyWithImpl<_FiderTag>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderTagToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderTag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.color, color) || other.color == color)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,color,isPublic);

@override
String toString() {
  return 'FiderTag(id: $id, name: $name, slug: $slug, color: $color, isPublic: $isPublic)';
}


}

/// @nodoc
abstract mixin class _$FiderTagCopyWith<$Res> implements $FiderTagCopyWith<$Res> {
  factory _$FiderTagCopyWith(_FiderTag value, $Res Function(_FiderTag) _then) = __$FiderTagCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String color, bool isPublic
});




}
/// @nodoc
class __$FiderTagCopyWithImpl<$Res>
    implements _$FiderTagCopyWith<$Res> {
  __$FiderTagCopyWithImpl(this._self, this._then);

  final _FiderTag _self;
  final $Res Function(_FiderTag) _then;

/// Create a copy of FiderTag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? color = null,Object? isPublic = null,}) {
  return _then(_FiderTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
