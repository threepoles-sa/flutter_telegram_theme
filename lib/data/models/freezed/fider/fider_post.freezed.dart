// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../fider/fider_post.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FiderPost {

 int get id; int get number; String get title; String get slug; String get description; DateTime get createdAt; FiderUser get user; bool get hasVoted; int get votesCount; int get commentsCount; String get status; FiderPostResponse? get response; List<String> get tags;
/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderPostCopyWith<FiderPost> get copyWith => _$FiderPostCopyWithImpl<FiderPost>(this as FiderPost, _$identity);

  /// Serializes this FiderPost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderPost&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.hasVoted, hasVoted) || other.hasVoted == hasVoted)&&(identical(other.votesCount, votesCount) || other.votesCount == votesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.response, response) || other.response == response)&&const DeepCollectionEquality().equals(other.tags, tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,title,slug,description,createdAt,user,hasVoted,votesCount,commentsCount,status,response,const DeepCollectionEquality().hash(tags));

@override
String toString() {
  return 'FiderPost(id: $id, number: $number, title: $title, slug: $slug, description: $description, createdAt: $createdAt, user: $user, hasVoted: $hasVoted, votesCount: $votesCount, commentsCount: $commentsCount, status: $status, response: $response, tags: $tags)';
}


}

/// @nodoc
abstract mixin class $FiderPostCopyWith<$Res>  {
  factory $FiderPostCopyWith(FiderPost value, $Res Function(FiderPost) _then) = _$FiderPostCopyWithImpl;
@useResult
$Res call({
 int id, int number, String title, String slug, String description, DateTime createdAt, FiderUser user, bool hasVoted, int votesCount, int commentsCount, String status, FiderPostResponse? response, List<String> tags
});


$FiderUserCopyWith<$Res> get user;$FiderPostResponseCopyWith<$Res>? get response;

}
/// @nodoc
class _$FiderPostCopyWithImpl<$Res>
    implements $FiderPostCopyWith<$Res> {
  _$FiderPostCopyWithImpl(this._self, this._then);

  final FiderPost _self;
  final $Res Function(FiderPost) _then;

/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? title = null,Object? slug = null,Object? description = null,Object? createdAt = null,Object? user = null,Object? hasVoted = null,Object? votesCount = null,Object? commentsCount = null,Object? status = null,Object? response = freezed,Object? tags = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,hasVoted: null == hasVoted ? _self.hasVoted : hasVoted // ignore: cast_nullable_to_non_nullable
as bool,votesCount: null == votesCount ? _self.votesCount : votesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,response: freezed == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as FiderPostResponse?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderPostResponseCopyWith<$Res>? get response {
    if (_self.response == null) {
    return null;
  }

  return $FiderPostResponseCopyWith<$Res>(_self.response!, (value) {
    return _then(_self.copyWith(response: value));
  });
}
}


/// Adds pattern-matching-related methods to [FiderPost].
extension FiderPostPatterns on FiderPost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderPost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderPost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderPost value)  $default,){
final _that = this;
switch (_that) {
case _FiderPost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderPost value)?  $default,){
final _that = this;
switch (_that) {
case _FiderPost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number,  String title,  String slug,  String description,  DateTime createdAt,  FiderUser user,  bool hasVoted,  int votesCount,  int commentsCount,  String status,  FiderPostResponse? response,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderPost() when $default != null:
return $default(_that.id,_that.number,_that.title,_that.slug,_that.description,_that.createdAt,_that.user,_that.hasVoted,_that.votesCount,_that.commentsCount,_that.status,_that.response,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number,  String title,  String slug,  String description,  DateTime createdAt,  FiderUser user,  bool hasVoted,  int votesCount,  int commentsCount,  String status,  FiderPostResponse? response,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _FiderPost():
return $default(_that.id,_that.number,_that.title,_that.slug,_that.description,_that.createdAt,_that.user,_that.hasVoted,_that.votesCount,_that.commentsCount,_that.status,_that.response,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number,  String title,  String slug,  String description,  DateTime createdAt,  FiderUser user,  bool hasVoted,  int votesCount,  int commentsCount,  String status,  FiderPostResponse? response,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _FiderPost() when $default != null:
return $default(_that.id,_that.number,_that.title,_that.slug,_that.description,_that.createdAt,_that.user,_that.hasVoted,_that.votesCount,_that.commentsCount,_that.status,_that.response,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderPost implements FiderPost {
  const _FiderPost({required this.id, required this.number, required this.title, required this.slug, required this.description, required this.createdAt, required this.user, required this.hasVoted, required this.votesCount, required this.commentsCount, required this.status, this.response, final  List<String> tags = const <String>[]}): _tags = tags;
  factory _FiderPost.fromJson(Map<String, dynamic> json) => _$FiderPostFromJson(json);

@override final  int id;
@override final  int number;
@override final  String title;
@override final  String slug;
@override final  String description;
@override final  DateTime createdAt;
@override final  FiderUser user;
@override final  bool hasVoted;
@override final  int votesCount;
@override final  int commentsCount;
@override final  String status;
@override final  FiderPostResponse? response;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderPostCopyWith<_FiderPost> get copyWith => __$FiderPostCopyWithImpl<_FiderPost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderPostToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderPost&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.hasVoted, hasVoted) || other.hasVoted == hasVoted)&&(identical(other.votesCount, votesCount) || other.votesCount == votesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.response, response) || other.response == response)&&const DeepCollectionEquality().equals(other._tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,title,slug,description,createdAt,user,hasVoted,votesCount,commentsCount,status,response,const DeepCollectionEquality().hash(_tags));

@override
String toString() {
  return 'FiderPost(id: $id, number: $number, title: $title, slug: $slug, description: $description, createdAt: $createdAt, user: $user, hasVoted: $hasVoted, votesCount: $votesCount, commentsCount: $commentsCount, status: $status, response: $response, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$FiderPostCopyWith<$Res> implements $FiderPostCopyWith<$Res> {
  factory _$FiderPostCopyWith(_FiderPost value, $Res Function(_FiderPost) _then) = __$FiderPostCopyWithImpl;
@override @useResult
$Res call({
 int id, int number, String title, String slug, String description, DateTime createdAt, FiderUser user, bool hasVoted, int votesCount, int commentsCount, String status, FiderPostResponse? response, List<String> tags
});


@override $FiderUserCopyWith<$Res> get user;@override $FiderPostResponseCopyWith<$Res>? get response;

}
/// @nodoc
class __$FiderPostCopyWithImpl<$Res>
    implements _$FiderPostCopyWith<$Res> {
  __$FiderPostCopyWithImpl(this._self, this._then);

  final _FiderPost _self;
  final $Res Function(_FiderPost) _then;

/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? title = null,Object? slug = null,Object? description = null,Object? createdAt = null,Object? user = null,Object? hasVoted = null,Object? votesCount = null,Object? commentsCount = null,Object? status = null,Object? response = freezed,Object? tags = null,}) {
  return _then(_FiderPost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,hasVoted: null == hasVoted ? _self.hasVoted : hasVoted // ignore: cast_nullable_to_non_nullable
as bool,votesCount: null == votesCount ? _self.votesCount : votesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,response: freezed == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as FiderPostResponse?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of FiderPost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderPostResponseCopyWith<$Res>? get response {
    if (_self.response == null) {
    return null;
  }

  return $FiderPostResponseCopyWith<$Res>(_self.response!, (value) {
    return _then(_self.copyWith(response: value));
  });
}
}


/// @nodoc
mixin _$FiderPostResponse {

 String get text; DateTime get respondedAt; FiderUser get user; int? get original;
/// Create a copy of FiderPostResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiderPostResponseCopyWith<FiderPostResponse> get copyWith => _$FiderPostResponseCopyWithImpl<FiderPostResponse>(this as FiderPostResponse, _$identity);

  /// Serializes this FiderPostResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiderPostResponse&&(identical(other.text, text) || other.text == text)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.original, original) || other.original == original));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,respondedAt,user,original);

@override
String toString() {
  return 'FiderPostResponse(text: $text, respondedAt: $respondedAt, user: $user, original: $original)';
}


}

/// @nodoc
abstract mixin class $FiderPostResponseCopyWith<$Res>  {
  factory $FiderPostResponseCopyWith(FiderPostResponse value, $Res Function(FiderPostResponse) _then) = _$FiderPostResponseCopyWithImpl;
@useResult
$Res call({
 String text, DateTime respondedAt, FiderUser user, int? original
});


$FiderUserCopyWith<$Res> get user;

}
/// @nodoc
class _$FiderPostResponseCopyWithImpl<$Res>
    implements $FiderPostResponseCopyWith<$Res> {
  _$FiderPostResponseCopyWithImpl(this._self, this._then);

  final FiderPostResponse _self;
  final $Res Function(FiderPostResponse) _then;

/// Create a copy of FiderPostResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? respondedAt = null,Object? user = null,Object? original = freezed,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,respondedAt: null == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of FiderPostResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FiderUserCopyWith<$Res> get user {
  
  return $FiderUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [FiderPostResponse].
extension FiderPostResponsePatterns on FiderPostResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FiderPostResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FiderPostResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FiderPostResponse value)  $default,){
final _that = this;
switch (_that) {
case _FiderPostResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FiderPostResponse value)?  $default,){
final _that = this;
switch (_that) {
case _FiderPostResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  DateTime respondedAt,  FiderUser user,  int? original)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FiderPostResponse() when $default != null:
return $default(_that.text,_that.respondedAt,_that.user,_that.original);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  DateTime respondedAt,  FiderUser user,  int? original)  $default,) {final _that = this;
switch (_that) {
case _FiderPostResponse():
return $default(_that.text,_that.respondedAt,_that.user,_that.original);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  DateTime respondedAt,  FiderUser user,  int? original)?  $default,) {final _that = this;
switch (_that) {
case _FiderPostResponse() when $default != null:
return $default(_that.text,_that.respondedAt,_that.user,_that.original);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FiderPostResponse implements FiderPostResponse {
  const _FiderPostResponse({required this.text, required this.respondedAt, required this.user, this.original});
  factory _FiderPostResponse.fromJson(Map<String, dynamic> json) => _$FiderPostResponseFromJson(json);

@override final  String text;
@override final  DateTime respondedAt;
@override final  FiderUser user;
@override final  int? original;

/// Create a copy of FiderPostResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiderPostResponseCopyWith<_FiderPostResponse> get copyWith => __$FiderPostResponseCopyWithImpl<_FiderPostResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FiderPostResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiderPostResponse&&(identical(other.text, text) || other.text == text)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt)&&(identical(other.user, user) || other.user == user)&&(identical(other.original, original) || other.original == original));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,respondedAt,user,original);

@override
String toString() {
  return 'FiderPostResponse(text: $text, respondedAt: $respondedAt, user: $user, original: $original)';
}


}

/// @nodoc
abstract mixin class _$FiderPostResponseCopyWith<$Res> implements $FiderPostResponseCopyWith<$Res> {
  factory _$FiderPostResponseCopyWith(_FiderPostResponse value, $Res Function(_FiderPostResponse) _then) = __$FiderPostResponseCopyWithImpl;
@override @useResult
$Res call({
 String text, DateTime respondedAt, FiderUser user, int? original
});


@override $FiderUserCopyWith<$Res> get user;

}
/// @nodoc
class __$FiderPostResponseCopyWithImpl<$Res>
    implements _$FiderPostResponseCopyWith<$Res> {
  __$FiderPostResponseCopyWithImpl(this._self, this._then);

  final _FiderPostResponse _self;
  final $Res Function(_FiderPostResponse) _then;

/// Create a copy of FiderPostResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? respondedAt = null,Object? user = null,Object? original = freezed,}) {
  return _then(_FiderPostResponse(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,respondedAt: null == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as FiderUser,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of FiderPostResponse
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
