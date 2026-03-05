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
mixin _$AvailableCampaign {

@JsonKey(fromJson: _stringFromDynamic) String get id; String get name; String? get description; String? get status;@JsonKey(name: 'country_code') String? get countryCode;@JsonKey(name: 'starts_at') DateTime? get startsAt;@JsonKey(name: 'ends_at') DateTime? get endsAt;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt; List<CampaignCategory>? get categories;
/// Create a copy of AvailableCampaign
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailableCampaignCopyWith<AvailableCampaign> get copyWith => _$AvailableCampaignCopyWithImpl<AvailableCampaign>(this as AvailableCampaign, _$identity);

  /// Serializes this AvailableCampaign to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AvailableCampaign&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.categories, categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,status,countryCode,startsAt,endsAt,createdAt,updatedAt,const DeepCollectionEquality().hash(categories));

@override
String toString() {
  return 'AvailableCampaign(id: $id, name: $name, description: $description, status: $status, countryCode: $countryCode, startsAt: $startsAt, endsAt: $endsAt, createdAt: $createdAt, updatedAt: $updatedAt, categories: $categories)';
}


}

/// @nodoc
abstract mixin class $AvailableCampaignCopyWith<$Res>  {
  factory $AvailableCampaignCopyWith(AvailableCampaign value, $Res Function(AvailableCampaign) _then) = _$AvailableCampaignCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id, String name, String? description, String? status,@JsonKey(name: 'country_code') String? countryCode,@JsonKey(name: 'starts_at') DateTime? startsAt,@JsonKey(name: 'ends_at') DateTime? endsAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt, List<CampaignCategory>? categories
});




}
/// @nodoc
class _$AvailableCampaignCopyWithImpl<$Res>
    implements $AvailableCampaignCopyWith<$Res> {
  _$AvailableCampaignCopyWithImpl(this._self, this._then);

  final AvailableCampaign _self;
  final $Res Function(AvailableCampaign) _then;

/// Create a copy of AvailableCampaign
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? status = freezed,Object? countryCode = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? categories = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,categories: freezed == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CampaignCategory>?,
  ));
}

}


/// Adds pattern-matching-related methods to [AvailableCampaign].
extension AvailableCampaignPatterns on AvailableCampaign {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AvailableCampaign value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AvailableCampaign() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AvailableCampaign value)  $default,){
final _that = this;
switch (_that) {
case _AvailableCampaign():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AvailableCampaign value)?  $default,){
final _that = this;
switch (_that) {
case _AvailableCampaign() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  List<CampaignCategory>? categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AvailableCampaign() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  List<CampaignCategory>? categories)  $default,) {final _that = this;
switch (_that) {
case _AvailableCampaign():
return $default(_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  List<CampaignCategory>? categories)?  $default,) {final _that = this;
switch (_that) {
case _AvailableCampaign() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.categories);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AvailableCampaign implements AvailableCampaign {
  const _AvailableCampaign({@JsonKey(fromJson: _stringFromDynamic) required this.id, required this.name, this.description, this.status, @JsonKey(name: 'country_code') this.countryCode, @JsonKey(name: 'starts_at') this.startsAt, @JsonKey(name: 'ends_at') this.endsAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, final  List<CampaignCategory>? categories}): _categories = categories;
  factory _AvailableCampaign.fromJson(Map<String, dynamic> json) => _$AvailableCampaignFromJson(json);

@override@JsonKey(fromJson: _stringFromDynamic) final  String id;
@override final  String name;
@override final  String? description;
@override final  String? status;
@override@JsonKey(name: 'country_code') final  String? countryCode;
@override@JsonKey(name: 'starts_at') final  DateTime? startsAt;
@override@JsonKey(name: 'ends_at') final  DateTime? endsAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
 final  List<CampaignCategory>? _categories;
@override List<CampaignCategory>? get categories {
  final value = _categories;
  if (value == null) return null;
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of AvailableCampaign
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailableCampaignCopyWith<_AvailableCampaign> get copyWith => __$AvailableCampaignCopyWithImpl<_AvailableCampaign>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AvailableCampaignToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AvailableCampaign&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._categories, _categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,status,countryCode,startsAt,endsAt,createdAt,updatedAt,const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'AvailableCampaign(id: $id, name: $name, description: $description, status: $status, countryCode: $countryCode, startsAt: $startsAt, endsAt: $endsAt, createdAt: $createdAt, updatedAt: $updatedAt, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$AvailableCampaignCopyWith<$Res> implements $AvailableCampaignCopyWith<$Res> {
  factory _$AvailableCampaignCopyWith(_AvailableCampaign value, $Res Function(_AvailableCampaign) _then) = __$AvailableCampaignCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id, String name, String? description, String? status,@JsonKey(name: 'country_code') String? countryCode,@JsonKey(name: 'starts_at') DateTime? startsAt,@JsonKey(name: 'ends_at') DateTime? endsAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt, List<CampaignCategory>? categories
});




}
/// @nodoc
class __$AvailableCampaignCopyWithImpl<$Res>
    implements _$AvailableCampaignCopyWith<$Res> {
  __$AvailableCampaignCopyWithImpl(this._self, this._then);

  final _AvailableCampaign _self;
  final $Res Function(_AvailableCampaign) _then;

/// Create a copy of AvailableCampaign
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? status = freezed,Object? countryCode = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? categories = freezed,}) {
  return _then(_AvailableCampaign(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,categories: freezed == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CampaignCategory>?,
  ));
}


}


/// @nodoc
mixin _$CampaignBenefit {

@JsonKey(fromJson: _stringFromDynamic) String get id;@JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic) String get campaignCategoryId;@JsonKey(name: 'benefit_key') String? get benefitKey;@JsonKey(name: 'benefit_value') String? get benefitValue; String get description;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of CampaignBenefit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignBenefitCopyWith<CampaignBenefit> get copyWith => _$CampaignBenefitCopyWithImpl<CampaignBenefit>(this as CampaignBenefit, _$identity);

  /// Serializes this CampaignBenefit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignBenefit&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignCategoryId, campaignCategoryId) || other.campaignCategoryId == campaignCategoryId)&&(identical(other.benefitKey, benefitKey) || other.benefitKey == benefitKey)&&(identical(other.benefitValue, benefitValue) || other.benefitValue == benefitValue)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,campaignCategoryId,benefitKey,benefitValue,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'CampaignBenefit(id: $id, campaignCategoryId: $campaignCategoryId, benefitKey: $benefitKey, benefitValue: $benefitValue, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $CampaignBenefitCopyWith<$Res>  {
  factory $CampaignBenefitCopyWith(CampaignBenefit value, $Res Function(CampaignBenefit) _then) = _$CampaignBenefitCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id,@JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic) String campaignCategoryId,@JsonKey(name: 'benefit_key') String? benefitKey,@JsonKey(name: 'benefit_value') String? benefitValue, String description,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$CampaignBenefitCopyWithImpl<$Res>
    implements $CampaignBenefitCopyWith<$Res> {
  _$CampaignBenefitCopyWithImpl(this._self, this._then);

  final CampaignBenefit _self;
  final $Res Function(CampaignBenefit) _then;

/// Create a copy of CampaignBenefit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? campaignCategoryId = null,Object? benefitKey = freezed,Object? benefitValue = freezed,Object? description = null,Object? isActive = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignCategoryId: null == campaignCategoryId ? _self.campaignCategoryId : campaignCategoryId // ignore: cast_nullable_to_non_nullable
as String,benefitKey: freezed == benefitKey ? _self.benefitKey : benefitKey // ignore: cast_nullable_to_non_nullable
as String?,benefitValue: freezed == benefitValue ? _self.benefitValue : benefitValue // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignBenefit].
extension CampaignBenefitPatterns on CampaignBenefit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignBenefit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignBenefit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignBenefit value)  $default,){
final _that = this;
switch (_that) {
case _CampaignBenefit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignBenefit value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignBenefit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic)  String campaignCategoryId, @JsonKey(name: 'benefit_key')  String? benefitKey, @JsonKey(name: 'benefit_value')  String? benefitValue,  String description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignBenefit() when $default != null:
return $default(_that.id,_that.campaignCategoryId,_that.benefitKey,_that.benefitValue,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic)  String campaignCategoryId, @JsonKey(name: 'benefit_key')  String? benefitKey, @JsonKey(name: 'benefit_value')  String? benefitValue,  String description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CampaignBenefit():
return $default(_that.id,_that.campaignCategoryId,_that.benefitKey,_that.benefitValue,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic)  String campaignCategoryId, @JsonKey(name: 'benefit_key')  String? benefitKey, @JsonKey(name: 'benefit_value')  String? benefitValue,  String description, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CampaignBenefit() when $default != null:
return $default(_that.id,_that.campaignCategoryId,_that.benefitKey,_that.benefitValue,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignBenefit implements CampaignBenefit {
  const _CampaignBenefit({@JsonKey(fromJson: _stringFromDynamic) required this.id, @JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic) required this.campaignCategoryId, @JsonKey(name: 'benefit_key') this.benefitKey, @JsonKey(name: 'benefit_value') this.benefitValue, required this.description, @JsonKey(name: 'is_active') required this.isActive, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _CampaignBenefit.fromJson(Map<String, dynamic> json) => _$CampaignBenefitFromJson(json);

@override@JsonKey(fromJson: _stringFromDynamic) final  String id;
@override@JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic) final  String campaignCategoryId;
@override@JsonKey(name: 'benefit_key') final  String? benefitKey;
@override@JsonKey(name: 'benefit_value') final  String? benefitValue;
@override final  String description;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of CampaignBenefit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignBenefitCopyWith<_CampaignBenefit> get copyWith => __$CampaignBenefitCopyWithImpl<_CampaignBenefit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignBenefitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignBenefit&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignCategoryId, campaignCategoryId) || other.campaignCategoryId == campaignCategoryId)&&(identical(other.benefitKey, benefitKey) || other.benefitKey == benefitKey)&&(identical(other.benefitValue, benefitValue) || other.benefitValue == benefitValue)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,campaignCategoryId,benefitKey,benefitValue,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'CampaignBenefit(id: $id, campaignCategoryId: $campaignCategoryId, benefitKey: $benefitKey, benefitValue: $benefitValue, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CampaignBenefitCopyWith<$Res> implements $CampaignBenefitCopyWith<$Res> {
  factory _$CampaignBenefitCopyWith(_CampaignBenefit value, $Res Function(_CampaignBenefit) _then) = __$CampaignBenefitCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id,@JsonKey(name: 'campaign_category_id', fromJson: _stringFromDynamic) String campaignCategoryId,@JsonKey(name: 'benefit_key') String? benefitKey,@JsonKey(name: 'benefit_value') String? benefitValue, String description,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$CampaignBenefitCopyWithImpl<$Res>
    implements _$CampaignBenefitCopyWith<$Res> {
  __$CampaignBenefitCopyWithImpl(this._self, this._then);

  final _CampaignBenefit _self;
  final $Res Function(_CampaignBenefit) _then;

/// Create a copy of CampaignBenefit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? campaignCategoryId = null,Object? benefitKey = freezed,Object? benefitValue = freezed,Object? description = null,Object? isActive = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_CampaignBenefit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignCategoryId: null == campaignCategoryId ? _self.campaignCategoryId : campaignCategoryId // ignore: cast_nullable_to_non_nullable
as String,benefitKey: freezed == benefitKey ? _self.benefitKey : benefitKey // ignore: cast_nullable_to_non_nullable
as String?,benefitValue: freezed == benefitValue ? _self.benefitValue : benefitValue // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CampaignCategory {

@JsonKey(fromJson: _stringFromDynamic) String get id;@JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic) String get campaignId; String get name;@JsonKey(name: 'discount_type') String get discountType;@JsonKey(name: 'discount_percent') double? get discountPercent;@JsonKey(name: 'discount_amount') double? get discountAmount;@JsonKey(name: 'max_discount_amount') double? get maxDiscountAmount;@JsonKey(name: 'max_uses_per_customer') int? get maxUsesPerCustomer;@JsonKey(name: 'max_uses_per_salon') int? get maxUsesPerSalon;@JsonKey(name: 'country_code') String? get countryCode; String get currency;@JsonKey(name: 'is_active') bool get isActive; List<CampaignBenefit>? get benefits;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of CampaignCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignCategoryCopyWith<CampaignCategory> get copyWith => _$CampaignCategoryCopyWithImpl<CampaignCategory>(this as CampaignCategory, _$identity);

  /// Serializes this CampaignCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignId, campaignId) || other.campaignId == campaignId)&&(identical(other.name, name) || other.name == name)&&(identical(other.discountType, discountType) || other.discountType == discountType)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.maxDiscountAmount, maxDiscountAmount) || other.maxDiscountAmount == maxDiscountAmount)&&(identical(other.maxUsesPerCustomer, maxUsesPerCustomer) || other.maxUsesPerCustomer == maxUsesPerCustomer)&&(identical(other.maxUsesPerSalon, maxUsesPerSalon) || other.maxUsesPerSalon == maxUsesPerSalon)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.benefits, benefits)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,campaignId,name,discountType,discountPercent,discountAmount,maxDiscountAmount,maxUsesPerCustomer,maxUsesPerSalon,countryCode,currency,isActive,const DeepCollectionEquality().hash(benefits),createdAt,updatedAt);

@override
String toString() {
  return 'CampaignCategory(id: $id, campaignId: $campaignId, name: $name, discountType: $discountType, discountPercent: $discountPercent, discountAmount: $discountAmount, maxDiscountAmount: $maxDiscountAmount, maxUsesPerCustomer: $maxUsesPerCustomer, maxUsesPerSalon: $maxUsesPerSalon, countryCode: $countryCode, currency: $currency, isActive: $isActive, benefits: $benefits, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $CampaignCategoryCopyWith<$Res>  {
  factory $CampaignCategoryCopyWith(CampaignCategory value, $Res Function(CampaignCategory) _then) = _$CampaignCategoryCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id,@JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic) String campaignId, String name,@JsonKey(name: 'discount_type') String discountType,@JsonKey(name: 'discount_percent') double? discountPercent,@JsonKey(name: 'discount_amount') double? discountAmount,@JsonKey(name: 'max_discount_amount') double? maxDiscountAmount,@JsonKey(name: 'max_uses_per_customer') int? maxUsesPerCustomer,@JsonKey(name: 'max_uses_per_salon') int? maxUsesPerSalon,@JsonKey(name: 'country_code') String? countryCode, String currency,@JsonKey(name: 'is_active') bool isActive, List<CampaignBenefit>? benefits,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$CampaignCategoryCopyWithImpl<$Res>
    implements $CampaignCategoryCopyWith<$Res> {
  _$CampaignCategoryCopyWithImpl(this._self, this._then);

  final CampaignCategory _self;
  final $Res Function(CampaignCategory) _then;

/// Create a copy of CampaignCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? campaignId = null,Object? name = null,Object? discountType = null,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? maxDiscountAmount = freezed,Object? maxUsesPerCustomer = freezed,Object? maxUsesPerSalon = freezed,Object? countryCode = freezed,Object? currency = null,Object? isActive = null,Object? benefits = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,discountType: null == discountType ? _self.discountType : discountType // ignore: cast_nullable_to_non_nullable
as String,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as double?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double?,maxDiscountAmount: freezed == maxDiscountAmount ? _self.maxDiscountAmount : maxDiscountAmount // ignore: cast_nullable_to_non_nullable
as double?,maxUsesPerCustomer: freezed == maxUsesPerCustomer ? _self.maxUsesPerCustomer : maxUsesPerCustomer // ignore: cast_nullable_to_non_nullable
as int?,maxUsesPerSalon: freezed == maxUsesPerSalon ? _self.maxUsesPerSalon : maxUsesPerSalon // ignore: cast_nullable_to_non_nullable
as int?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,benefits: freezed == benefits ? _self.benefits : benefits // ignore: cast_nullable_to_non_nullable
as List<CampaignBenefit>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignCategory].
extension CampaignCategoryPatterns on CampaignCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignCategory value)  $default,){
final _that = this;
switch (_that) {
case _CampaignCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignCategory value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic)  String campaignId,  String name, @JsonKey(name: 'discount_type')  String discountType, @JsonKey(name: 'discount_percent')  double? discountPercent, @JsonKey(name: 'discount_amount')  double? discountAmount, @JsonKey(name: 'max_discount_amount')  double? maxDiscountAmount, @JsonKey(name: 'max_uses_per_customer')  int? maxUsesPerCustomer, @JsonKey(name: 'max_uses_per_salon')  int? maxUsesPerSalon, @JsonKey(name: 'country_code')  String? countryCode,  String currency, @JsonKey(name: 'is_active')  bool isActive,  List<CampaignBenefit>? benefits, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignCategory() when $default != null:
return $default(_that.id,_that.campaignId,_that.name,_that.discountType,_that.discountPercent,_that.discountAmount,_that.maxDiscountAmount,_that.maxUsesPerCustomer,_that.maxUsesPerSalon,_that.countryCode,_that.currency,_that.isActive,_that.benefits,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic)  String campaignId,  String name, @JsonKey(name: 'discount_type')  String discountType, @JsonKey(name: 'discount_percent')  double? discountPercent, @JsonKey(name: 'discount_amount')  double? discountAmount, @JsonKey(name: 'max_discount_amount')  double? maxDiscountAmount, @JsonKey(name: 'max_uses_per_customer')  int? maxUsesPerCustomer, @JsonKey(name: 'max_uses_per_salon')  int? maxUsesPerSalon, @JsonKey(name: 'country_code')  String? countryCode,  String currency, @JsonKey(name: 'is_active')  bool isActive,  List<CampaignBenefit>? benefits, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CampaignCategory():
return $default(_that.id,_that.campaignId,_that.name,_that.discountType,_that.discountPercent,_that.discountAmount,_that.maxDiscountAmount,_that.maxUsesPerCustomer,_that.maxUsesPerSalon,_that.countryCode,_that.currency,_that.isActive,_that.benefits,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _stringFromDynamic)  String id, @JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic)  String campaignId,  String name, @JsonKey(name: 'discount_type')  String discountType, @JsonKey(name: 'discount_percent')  double? discountPercent, @JsonKey(name: 'discount_amount')  double? discountAmount, @JsonKey(name: 'max_discount_amount')  double? maxDiscountAmount, @JsonKey(name: 'max_uses_per_customer')  int? maxUsesPerCustomer, @JsonKey(name: 'max_uses_per_salon')  int? maxUsesPerSalon, @JsonKey(name: 'country_code')  String? countryCode,  String currency, @JsonKey(name: 'is_active')  bool isActive,  List<CampaignBenefit>? benefits, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CampaignCategory() when $default != null:
return $default(_that.id,_that.campaignId,_that.name,_that.discountType,_that.discountPercent,_that.discountAmount,_that.maxDiscountAmount,_that.maxUsesPerCustomer,_that.maxUsesPerSalon,_that.countryCode,_that.currency,_that.isActive,_that.benefits,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignCategory implements CampaignCategory {
  const _CampaignCategory({@JsonKey(fromJson: _stringFromDynamic) required this.id, @JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic) required this.campaignId, required this.name, @JsonKey(name: 'discount_type') required this.discountType, @JsonKey(name: 'discount_percent') this.discountPercent, @JsonKey(name: 'discount_amount') this.discountAmount, @JsonKey(name: 'max_discount_amount') this.maxDiscountAmount, @JsonKey(name: 'max_uses_per_customer') this.maxUsesPerCustomer, @JsonKey(name: 'max_uses_per_salon') this.maxUsesPerSalon, @JsonKey(name: 'country_code') this.countryCode, required this.currency, @JsonKey(name: 'is_active') required this.isActive, final  List<CampaignBenefit>? benefits, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _benefits = benefits;
  factory _CampaignCategory.fromJson(Map<String, dynamic> json) => _$CampaignCategoryFromJson(json);

@override@JsonKey(fromJson: _stringFromDynamic) final  String id;
@override@JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic) final  String campaignId;
@override final  String name;
@override@JsonKey(name: 'discount_type') final  String discountType;
@override@JsonKey(name: 'discount_percent') final  double? discountPercent;
@override@JsonKey(name: 'discount_amount') final  double? discountAmount;
@override@JsonKey(name: 'max_discount_amount') final  double? maxDiscountAmount;
@override@JsonKey(name: 'max_uses_per_customer') final  int? maxUsesPerCustomer;
@override@JsonKey(name: 'max_uses_per_salon') final  int? maxUsesPerSalon;
@override@JsonKey(name: 'country_code') final  String? countryCode;
@override final  String currency;
@override@JsonKey(name: 'is_active') final  bool isActive;
 final  List<CampaignBenefit>? _benefits;
@override List<CampaignBenefit>? get benefits {
  final value = _benefits;
  if (value == null) return null;
  if (_benefits is EqualUnmodifiableListView) return _benefits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of CampaignCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignCategoryCopyWith<_CampaignCategory> get copyWith => __$CampaignCategoryCopyWithImpl<_CampaignCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.campaignId, campaignId) || other.campaignId == campaignId)&&(identical(other.name, name) || other.name == name)&&(identical(other.discountType, discountType) || other.discountType == discountType)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.maxDiscountAmount, maxDiscountAmount) || other.maxDiscountAmount == maxDiscountAmount)&&(identical(other.maxUsesPerCustomer, maxUsesPerCustomer) || other.maxUsesPerCustomer == maxUsesPerCustomer)&&(identical(other.maxUsesPerSalon, maxUsesPerSalon) || other.maxUsesPerSalon == maxUsesPerSalon)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other._benefits, _benefits)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,campaignId,name,discountType,discountPercent,discountAmount,maxDiscountAmount,maxUsesPerCustomer,maxUsesPerSalon,countryCode,currency,isActive,const DeepCollectionEquality().hash(_benefits),createdAt,updatedAt);

@override
String toString() {
  return 'CampaignCategory(id: $id, campaignId: $campaignId, name: $name, discountType: $discountType, discountPercent: $discountPercent, discountAmount: $discountAmount, maxDiscountAmount: $maxDiscountAmount, maxUsesPerCustomer: $maxUsesPerCustomer, maxUsesPerSalon: $maxUsesPerSalon, countryCode: $countryCode, currency: $currency, isActive: $isActive, benefits: $benefits, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CampaignCategoryCopyWith<$Res> implements $CampaignCategoryCopyWith<$Res> {
  factory _$CampaignCategoryCopyWith(_CampaignCategory value, $Res Function(_CampaignCategory) _then) = __$CampaignCategoryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id,@JsonKey(name: 'campaign_id', fromJson: _stringFromDynamic) String campaignId, String name,@JsonKey(name: 'discount_type') String discountType,@JsonKey(name: 'discount_percent') double? discountPercent,@JsonKey(name: 'discount_amount') double? discountAmount,@JsonKey(name: 'max_discount_amount') double? maxDiscountAmount,@JsonKey(name: 'max_uses_per_customer') int? maxUsesPerCustomer,@JsonKey(name: 'max_uses_per_salon') int? maxUsesPerSalon,@JsonKey(name: 'country_code') String? countryCode, String currency,@JsonKey(name: 'is_active') bool isActive, List<CampaignBenefit>? benefits,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$CampaignCategoryCopyWithImpl<$Res>
    implements _$CampaignCategoryCopyWith<$Res> {
  __$CampaignCategoryCopyWithImpl(this._self, this._then);

  final _CampaignCategory _self;
  final $Res Function(_CampaignCategory) _then;

/// Create a copy of CampaignCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? campaignId = null,Object? name = null,Object? discountType = null,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? maxDiscountAmount = freezed,Object? maxUsesPerCustomer = freezed,Object? maxUsesPerSalon = freezed,Object? countryCode = freezed,Object? currency = null,Object? isActive = null,Object? benefits = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_CampaignCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,campaignId: null == campaignId ? _self.campaignId : campaignId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,discountType: null == discountType ? _self.discountType : discountType // ignore: cast_nullable_to_non_nullable
as String,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as double?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double?,maxDiscountAmount: freezed == maxDiscountAmount ? _self.maxDiscountAmount : maxDiscountAmount // ignore: cast_nullable_to_non_nullable
as double?,maxUsesPerCustomer: freezed == maxUsesPerCustomer ? _self.maxUsesPerCustomer : maxUsesPerCustomer // ignore: cast_nullable_to_non_nullable
as int?,maxUsesPerSalon: freezed == maxUsesPerSalon ? _self.maxUsesPerSalon : maxUsesPerSalon // ignore: cast_nullable_to_non_nullable
as int?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,benefits: freezed == benefits ? _self._benefits : benefits // ignore: cast_nullable_to_non_nullable
as List<CampaignBenefit>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CampaignProfile {

/// existing convenience values used by UI logic
 bool get enabled; CampaignType get type; Duration get remainingTime; Duration get totalDuration;// full payload fields (optional)
 int? get id; String? get name; String? get description; String? get status;@JsonKey(name: 'country_code') String? get countryCode;@JsonKey(name: 'starts_at') DateTime? get startsAt;@JsonKey(name: 'ends_at') DateTime? get endsAt;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'selected_category') CampaignCategory? get selectedCategory;@JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic) String? get campaignSalonId;@JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic) String? get salonId;@JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic) String? get organizationId;@JsonKey(name: 'campaign_salon_status') String? get campaignSalonStatus;
/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignProfileCopyWith<CampaignProfile> get copyWith => _$CampaignProfileCopyWithImpl<CampaignProfile>(this as CampaignProfile, _$identity);

  /// Serializes this CampaignProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignProfile&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.remainingTime, remainingTime) || other.remainingTime == remainingTime)&&(identical(other.totalDuration, totalDuration) || other.totalDuration == totalDuration)&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.campaignSalonId, campaignSalonId) || other.campaignSalonId == campaignSalonId)&&(identical(other.salonId, salonId) || other.salonId == salonId)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.campaignSalonStatus, campaignSalonStatus) || other.campaignSalonStatus == campaignSalonStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,type,remainingTime,totalDuration,id,name,description,status,countryCode,startsAt,endsAt,createdAt,updatedAt,selectedCategory,campaignSalonId,salonId,organizationId,campaignSalonStatus);

@override
String toString() {
  return 'CampaignProfile(enabled: $enabled, type: $type, remainingTime: $remainingTime, totalDuration: $totalDuration, id: $id, name: $name, description: $description, status: $status, countryCode: $countryCode, startsAt: $startsAt, endsAt: $endsAt, createdAt: $createdAt, updatedAt: $updatedAt, selectedCategory: $selectedCategory, campaignSalonId: $campaignSalonId, salonId: $salonId, organizationId: $organizationId, campaignSalonStatus: $campaignSalonStatus)';
}


}

/// @nodoc
abstract mixin class $CampaignProfileCopyWith<$Res>  {
  factory $CampaignProfileCopyWith(CampaignProfile value, $Res Function(CampaignProfile) _then) = _$CampaignProfileCopyWithImpl;
@useResult
$Res call({
 bool enabled, CampaignType type, Duration remainingTime, Duration totalDuration, int? id, String? name, String? description, String? status,@JsonKey(name: 'country_code') String? countryCode,@JsonKey(name: 'starts_at') DateTime? startsAt,@JsonKey(name: 'ends_at') DateTime? endsAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'selected_category') CampaignCategory? selectedCategory,@JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic) String? campaignSalonId,@JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic) String? salonId,@JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic) String? organizationId,@JsonKey(name: 'campaign_salon_status') String? campaignSalonStatus
});


$CampaignCategoryCopyWith<$Res>? get selectedCategory;

}
/// @nodoc
class _$CampaignProfileCopyWithImpl<$Res>
    implements $CampaignProfileCopyWith<$Res> {
  _$CampaignProfileCopyWithImpl(this._self, this._then);

  final CampaignProfile _self;
  final $Res Function(CampaignProfile) _then;

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? type = null,Object? remainingTime = null,Object? totalDuration = null,Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? status = freezed,Object? countryCode = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? selectedCategory = freezed,Object? campaignSalonId = freezed,Object? salonId = freezed,Object? organizationId = freezed,Object? campaignSalonStatus = freezed,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CampaignType,remainingTime: null == remainingTime ? _self.remainingTime : remainingTime // ignore: cast_nullable_to_non_nullable
as Duration,totalDuration: null == totalDuration ? _self.totalDuration : totalDuration // ignore: cast_nullable_to_non_nullable
as Duration,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as CampaignCategory?,campaignSalonId: freezed == campaignSalonId ? _self.campaignSalonId : campaignSalonId // ignore: cast_nullable_to_non_nullable
as String?,salonId: freezed == salonId ? _self.salonId : salonId // ignore: cast_nullable_to_non_nullable
as String?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,campaignSalonStatus: freezed == campaignSalonStatus ? _self.campaignSalonStatus : campaignSalonStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CampaignCategoryCopyWith<$Res>? get selectedCategory {
    if (_self.selectedCategory == null) {
    return null;
  }

  return $CampaignCategoryCopyWith<$Res>(_self.selectedCategory!, (value) {
    return _then(_self.copyWith(selectedCategory: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration,  int? id,  String? name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'selected_category')  CampaignCategory? selectedCategory, @JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic)  String? campaignSalonId, @JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic)  String? salonId, @JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic)  String? organizationId, @JsonKey(name: 'campaign_salon_status')  String? campaignSalonStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration,_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.selectedCategory,_that.campaignSalonId,_that.salonId,_that.organizationId,_that.campaignSalonStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration,  int? id,  String? name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'selected_category')  CampaignCategory? selectedCategory, @JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic)  String? campaignSalonId, @JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic)  String? salonId, @JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic)  String? organizationId, @JsonKey(name: 'campaign_salon_status')  String? campaignSalonStatus)  $default,) {final _that = this;
switch (_that) {
case _CampaignProfile():
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration,_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.selectedCategory,_that.campaignSalonId,_that.salonId,_that.organizationId,_that.campaignSalonStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  CampaignType type,  Duration remainingTime,  Duration totalDuration,  int? id,  String? name,  String? description,  String? status, @JsonKey(name: 'country_code')  String? countryCode, @JsonKey(name: 'starts_at')  DateTime? startsAt, @JsonKey(name: 'ends_at')  DateTime? endsAt, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'selected_category')  CampaignCategory? selectedCategory, @JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic)  String? campaignSalonId, @JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic)  String? salonId, @JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic)  String? organizationId, @JsonKey(name: 'campaign_salon_status')  String? campaignSalonStatus)?  $default,) {final _that = this;
switch (_that) {
case _CampaignProfile() when $default != null:
return $default(_that.enabled,_that.type,_that.remainingTime,_that.totalDuration,_that.id,_that.name,_that.description,_that.status,_that.countryCode,_that.startsAt,_that.endsAt,_that.createdAt,_that.updatedAt,_that.selectedCategory,_that.campaignSalonId,_that.salonId,_that.organizationId,_that.campaignSalonStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignProfile implements CampaignProfile {
  const _CampaignProfile({required this.enabled, required this.type, required this.remainingTime, required this.totalDuration, this.id, this.name, this.description, this.status, @JsonKey(name: 'country_code') this.countryCode, @JsonKey(name: 'starts_at') this.startsAt, @JsonKey(name: 'ends_at') this.endsAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'selected_category') this.selectedCategory, @JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic) this.campaignSalonId, @JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic) this.salonId, @JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic) this.organizationId, @JsonKey(name: 'campaign_salon_status') this.campaignSalonStatus});
  factory _CampaignProfile.fromJson(Map<String, dynamic> json) => _$CampaignProfileFromJson(json);

/// existing convenience values used by UI logic
@override final  bool enabled;
@override final  CampaignType type;
@override final  Duration remainingTime;
@override final  Duration totalDuration;
// full payload fields (optional)
@override final  int? id;
@override final  String? name;
@override final  String? description;
@override final  String? status;
@override@JsonKey(name: 'country_code') final  String? countryCode;
@override@JsonKey(name: 'starts_at') final  DateTime? startsAt;
@override@JsonKey(name: 'ends_at') final  DateTime? endsAt;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'selected_category') final  CampaignCategory? selectedCategory;
@override@JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic) final  String? campaignSalonId;
@override@JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic) final  String? salonId;
@override@JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic) final  String? organizationId;
@override@JsonKey(name: 'campaign_salon_status') final  String? campaignSalonStatus;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignProfile&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.remainingTime, remainingTime) || other.remainingTime == remainingTime)&&(identical(other.totalDuration, totalDuration) || other.totalDuration == totalDuration)&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.campaignSalonId, campaignSalonId) || other.campaignSalonId == campaignSalonId)&&(identical(other.salonId, salonId) || other.salonId == salonId)&&(identical(other.organizationId, organizationId) || other.organizationId == organizationId)&&(identical(other.campaignSalonStatus, campaignSalonStatus) || other.campaignSalonStatus == campaignSalonStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,type,remainingTime,totalDuration,id,name,description,status,countryCode,startsAt,endsAt,createdAt,updatedAt,selectedCategory,campaignSalonId,salonId,organizationId,campaignSalonStatus);

@override
String toString() {
  return 'CampaignProfile(enabled: $enabled, type: $type, remainingTime: $remainingTime, totalDuration: $totalDuration, id: $id, name: $name, description: $description, status: $status, countryCode: $countryCode, startsAt: $startsAt, endsAt: $endsAt, createdAt: $createdAt, updatedAt: $updatedAt, selectedCategory: $selectedCategory, campaignSalonId: $campaignSalonId, salonId: $salonId, organizationId: $organizationId, campaignSalonStatus: $campaignSalonStatus)';
}


}

/// @nodoc
abstract mixin class _$CampaignProfileCopyWith<$Res> implements $CampaignProfileCopyWith<$Res> {
  factory _$CampaignProfileCopyWith(_CampaignProfile value, $Res Function(_CampaignProfile) _then) = __$CampaignProfileCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, CampaignType type, Duration remainingTime, Duration totalDuration, int? id, String? name, String? description, String? status,@JsonKey(name: 'country_code') String? countryCode,@JsonKey(name: 'starts_at') DateTime? startsAt,@JsonKey(name: 'ends_at') DateTime? endsAt,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'selected_category') CampaignCategory? selectedCategory,@JsonKey(name: 'campaign_salon_id', fromJson: _nullableStringFromDynamic) String? campaignSalonId,@JsonKey(name: 'salon_id', fromJson: _nullableStringFromDynamic) String? salonId,@JsonKey(name: 'organization_id', fromJson: _nullableStringFromDynamic) String? organizationId,@JsonKey(name: 'campaign_salon_status') String? campaignSalonStatus
});


@override $CampaignCategoryCopyWith<$Res>? get selectedCategory;

}
/// @nodoc
class __$CampaignProfileCopyWithImpl<$Res>
    implements _$CampaignProfileCopyWith<$Res> {
  __$CampaignProfileCopyWithImpl(this._self, this._then);

  final _CampaignProfile _self;
  final $Res Function(_CampaignProfile) _then;

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? type = null,Object? remainingTime = null,Object? totalDuration = null,Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? status = freezed,Object? countryCode = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? selectedCategory = freezed,Object? campaignSalonId = freezed,Object? salonId = freezed,Object? organizationId = freezed,Object? campaignSalonStatus = freezed,}) {
  return _then(_CampaignProfile(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CampaignType,remainingTime: null == remainingTime ? _self.remainingTime : remainingTime // ignore: cast_nullable_to_non_nullable
as Duration,totalDuration: null == totalDuration ? _self.totalDuration : totalDuration // ignore: cast_nullable_to_non_nullable
as Duration,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as CampaignCategory?,campaignSalonId: freezed == campaignSalonId ? _self.campaignSalonId : campaignSalonId // ignore: cast_nullable_to_non_nullable
as String?,salonId: freezed == salonId ? _self.salonId : salonId // ignore: cast_nullable_to_non_nullable
as String?,organizationId: freezed == organizationId ? _self.organizationId : organizationId // ignore: cast_nullable_to_non_nullable
as String?,campaignSalonStatus: freezed == campaignSalonStatus ? _self.campaignSalonStatus : campaignSalonStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of CampaignProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CampaignCategoryCopyWith<$Res>? get selectedCategory {
    if (_self.selectedCategory == null) {
    return null;
  }

  return $CampaignCategoryCopyWith<$Res>(_self.selectedCategory!, (value) {
    return _then(_self.copyWith(selectedCategory: value));
  });
}
}


/// @nodoc
mixin _$CampaignMediaRequest {

@JsonKey(fromJson: _stringFromDynamic) String get id; String? get note;@JsonKey(name: 'media_url') String? get mediaUrl;
/// Create a copy of CampaignMediaRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CampaignMediaRequestCopyWith<CampaignMediaRequest> get copyWith => _$CampaignMediaRequestCopyWithImpl<CampaignMediaRequest>(this as CampaignMediaRequest, _$identity);

  /// Serializes this CampaignMediaRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CampaignMediaRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.note, note) || other.note == note)&&(identical(other.mediaUrl, mediaUrl) || other.mediaUrl == mediaUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,note,mediaUrl);

@override
String toString() {
  return 'CampaignMediaRequest(id: $id, note: $note, mediaUrl: $mediaUrl)';
}


}

/// @nodoc
abstract mixin class $CampaignMediaRequestCopyWith<$Res>  {
  factory $CampaignMediaRequestCopyWith(CampaignMediaRequest value, $Res Function(CampaignMediaRequest) _then) = _$CampaignMediaRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id, String? note,@JsonKey(name: 'media_url') String? mediaUrl
});




}
/// @nodoc
class _$CampaignMediaRequestCopyWithImpl<$Res>
    implements $CampaignMediaRequestCopyWith<$Res> {
  _$CampaignMediaRequestCopyWithImpl(this._self, this._then);

  final CampaignMediaRequest _self;
  final $Res Function(CampaignMediaRequest) _then;

/// Create a copy of CampaignMediaRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? note = freezed,Object? mediaUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaUrl: freezed == mediaUrl ? _self.mediaUrl : mediaUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CampaignMediaRequest].
extension CampaignMediaRequestPatterns on CampaignMediaRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CampaignMediaRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CampaignMediaRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CampaignMediaRequest value)  $default,){
final _that = this;
switch (_that) {
case _CampaignMediaRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CampaignMediaRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CampaignMediaRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String? note, @JsonKey(name: 'media_url')  String? mediaUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CampaignMediaRequest() when $default != null:
return $default(_that.id,_that.note,_that.mediaUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String? note, @JsonKey(name: 'media_url')  String? mediaUrl)  $default,) {final _that = this;
switch (_that) {
case _CampaignMediaRequest():
return $default(_that.id,_that.note,_that.mediaUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _stringFromDynamic)  String id,  String? note, @JsonKey(name: 'media_url')  String? mediaUrl)?  $default,) {final _that = this;
switch (_that) {
case _CampaignMediaRequest() when $default != null:
return $default(_that.id,_that.note,_that.mediaUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CampaignMediaRequest implements CampaignMediaRequest {
  const _CampaignMediaRequest({@JsonKey(fromJson: _stringFromDynamic) required this.id, this.note, @JsonKey(name: 'media_url') this.mediaUrl});
  factory _CampaignMediaRequest.fromJson(Map<String, dynamic> json) => _$CampaignMediaRequestFromJson(json);

@override@JsonKey(fromJson: _stringFromDynamic) final  String id;
@override final  String? note;
@override@JsonKey(name: 'media_url') final  String? mediaUrl;

/// Create a copy of CampaignMediaRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CampaignMediaRequestCopyWith<_CampaignMediaRequest> get copyWith => __$CampaignMediaRequestCopyWithImpl<_CampaignMediaRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CampaignMediaRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CampaignMediaRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.note, note) || other.note == note)&&(identical(other.mediaUrl, mediaUrl) || other.mediaUrl == mediaUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,note,mediaUrl);

@override
String toString() {
  return 'CampaignMediaRequest(id: $id, note: $note, mediaUrl: $mediaUrl)';
}


}

/// @nodoc
abstract mixin class _$CampaignMediaRequestCopyWith<$Res> implements $CampaignMediaRequestCopyWith<$Res> {
  factory _$CampaignMediaRequestCopyWith(_CampaignMediaRequest value, $Res Function(_CampaignMediaRequest) _then) = __$CampaignMediaRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _stringFromDynamic) String id, String? note,@JsonKey(name: 'media_url') String? mediaUrl
});




}
/// @nodoc
class __$CampaignMediaRequestCopyWithImpl<$Res>
    implements _$CampaignMediaRequestCopyWith<$Res> {
  __$CampaignMediaRequestCopyWithImpl(this._self, this._then);

  final _CampaignMediaRequest _self;
  final $Res Function(_CampaignMediaRequest) _then;

/// Create a copy of CampaignMediaRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? note = freezed,Object? mediaUrl = freezed,}) {
  return _then(_CampaignMediaRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaUrl: freezed == mediaUrl ? _self.mediaUrl : mediaUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
