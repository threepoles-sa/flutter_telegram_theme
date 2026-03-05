// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../user_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserPreferences {

 String? get language; String get dateFormat; String get timeFormat; double get extraFontSize; bool get showReservationCalendarLegend; ServicesOrderOption get servicesOrderOption; Map<String, int> get serviceOrder; Map<String, int> get servicePackageOrder; Map<String, int> get serviceCounter; Map<String, int> get servicePackageCounter; bool get isCashierModeEnabled; PaymentMethod get defaultPaymentMethod; bool get showSupportTeamCard; bool get isDarkModeEnabled;/// Show the card that encourages users to download the app on the web version
 bool get showDownloadAppCard;/// Tracks how often a route/page is visited for Home quick access ranking.
 Map<String, int> get quickAccessPageFrequency;/// Tracks last-visit epoch milliseconds per route/page for recency boosting.
 Map<String, int> get quickAccessPageLastVisitedAt;/// Route names the user has pinned to always appear at the top of Quick
/// Access, in the order they were pinned.
 List<String> get quickAccessPinnedRoutes;/// Route names the user has explicitly dismissed from Quick Access.
/// Hidden routes are never shown regardless of their score.
 List<String> get quickAccessHiddenRoutes;/// Maximum number of Quick Access buttons shown on the home screen.
 int get quickAccessLimit;
/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<UserPreferences> get copyWith => _$UserPreferencesCopyWithImpl<UserPreferences>(this as UserPreferences, _$identity);

  /// Serializes this UserPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferences&&(identical(other.language, language) || other.language == language)&&(identical(other.dateFormat, dateFormat) || other.dateFormat == dateFormat)&&(identical(other.timeFormat, timeFormat) || other.timeFormat == timeFormat)&&(identical(other.extraFontSize, extraFontSize) || other.extraFontSize == extraFontSize)&&(identical(other.showReservationCalendarLegend, showReservationCalendarLegend) || other.showReservationCalendarLegend == showReservationCalendarLegend)&&(identical(other.servicesOrderOption, servicesOrderOption) || other.servicesOrderOption == servicesOrderOption)&&const DeepCollectionEquality().equals(other.serviceOrder, serviceOrder)&&const DeepCollectionEquality().equals(other.servicePackageOrder, servicePackageOrder)&&const DeepCollectionEquality().equals(other.serviceCounter, serviceCounter)&&const DeepCollectionEquality().equals(other.servicePackageCounter, servicePackageCounter)&&(identical(other.isCashierModeEnabled, isCashierModeEnabled) || other.isCashierModeEnabled == isCashierModeEnabled)&&(identical(other.defaultPaymentMethod, defaultPaymentMethod) || other.defaultPaymentMethod == defaultPaymentMethod)&&(identical(other.showSupportTeamCard, showSupportTeamCard) || other.showSupportTeamCard == showSupportTeamCard)&&(identical(other.isDarkModeEnabled, isDarkModeEnabled) || other.isDarkModeEnabled == isDarkModeEnabled)&&(identical(other.showDownloadAppCard, showDownloadAppCard) || other.showDownloadAppCard == showDownloadAppCard)&&const DeepCollectionEquality().equals(other.quickAccessPageFrequency, quickAccessPageFrequency)&&const DeepCollectionEquality().equals(other.quickAccessPageLastVisitedAt, quickAccessPageLastVisitedAt)&&const DeepCollectionEquality().equals(other.quickAccessPinnedRoutes, quickAccessPinnedRoutes)&&const DeepCollectionEquality().equals(other.quickAccessHiddenRoutes, quickAccessHiddenRoutes)&&(identical(other.quickAccessLimit, quickAccessLimit) || other.quickAccessLimit == quickAccessLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,language,dateFormat,timeFormat,extraFontSize,showReservationCalendarLegend,servicesOrderOption,const DeepCollectionEquality().hash(serviceOrder),const DeepCollectionEquality().hash(servicePackageOrder),const DeepCollectionEquality().hash(serviceCounter),const DeepCollectionEquality().hash(servicePackageCounter),isCashierModeEnabled,defaultPaymentMethod,showSupportTeamCard,isDarkModeEnabled,showDownloadAppCard,const DeepCollectionEquality().hash(quickAccessPageFrequency),const DeepCollectionEquality().hash(quickAccessPageLastVisitedAt),const DeepCollectionEquality().hash(quickAccessPinnedRoutes),const DeepCollectionEquality().hash(quickAccessHiddenRoutes),quickAccessLimit]);

@override
String toString() {
  return 'UserPreferences(language: $language, dateFormat: $dateFormat, timeFormat: $timeFormat, extraFontSize: $extraFontSize, showReservationCalendarLegend: $showReservationCalendarLegend, servicesOrderOption: $servicesOrderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder, serviceCounter: $serviceCounter, servicePackageCounter: $servicePackageCounter, isCashierModeEnabled: $isCashierModeEnabled, defaultPaymentMethod: $defaultPaymentMethod, showSupportTeamCard: $showSupportTeamCard, isDarkModeEnabled: $isDarkModeEnabled, showDownloadAppCard: $showDownloadAppCard, quickAccessPageFrequency: $quickAccessPageFrequency, quickAccessPageLastVisitedAt: $quickAccessPageLastVisitedAt, quickAccessPinnedRoutes: $quickAccessPinnedRoutes, quickAccessHiddenRoutes: $quickAccessHiddenRoutes, quickAccessLimit: $quickAccessLimit)';
}


}

/// @nodoc
abstract mixin class $UserPreferencesCopyWith<$Res>  {
  factory $UserPreferencesCopyWith(UserPreferences value, $Res Function(UserPreferences) _then) = _$UserPreferencesCopyWithImpl;
@useResult
$Res call({
 String? language, String dateFormat, String timeFormat, double extraFontSize, bool showReservationCalendarLegend, ServicesOrderOption servicesOrderOption, Map<String, int> serviceOrder, Map<String, int> servicePackageOrder, Map<String, int> serviceCounter, Map<String, int> servicePackageCounter, bool isCashierModeEnabled, PaymentMethod defaultPaymentMethod, bool showSupportTeamCard, bool isDarkModeEnabled, bool showDownloadAppCard, Map<String, int> quickAccessPageFrequency, Map<String, int> quickAccessPageLastVisitedAt, List<String> quickAccessPinnedRoutes, List<String> quickAccessHiddenRoutes, int quickAccessLimit
});




}
/// @nodoc
class _$UserPreferencesCopyWithImpl<$Res>
    implements $UserPreferencesCopyWith<$Res> {
  _$UserPreferencesCopyWithImpl(this._self, this._then);

  final UserPreferences _self;
  final $Res Function(UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = freezed,Object? dateFormat = null,Object? timeFormat = null,Object? extraFontSize = null,Object? showReservationCalendarLegend = null,Object? servicesOrderOption = null,Object? serviceOrder = null,Object? servicePackageOrder = null,Object? serviceCounter = null,Object? servicePackageCounter = null,Object? isCashierModeEnabled = null,Object? defaultPaymentMethod = null,Object? showSupportTeamCard = null,Object? isDarkModeEnabled = null,Object? showDownloadAppCard = null,Object? quickAccessPageFrequency = null,Object? quickAccessPageLastVisitedAt = null,Object? quickAccessPinnedRoutes = null,Object? quickAccessHiddenRoutes = null,Object? quickAccessLimit = null,}) {
  return _then(_self.copyWith(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,dateFormat: null == dateFormat ? _self.dateFormat : dateFormat // ignore: cast_nullable_to_non_nullable
as String,timeFormat: null == timeFormat ? _self.timeFormat : timeFormat // ignore: cast_nullable_to_non_nullable
as String,extraFontSize: null == extraFontSize ? _self.extraFontSize : extraFontSize // ignore: cast_nullable_to_non_nullable
as double,showReservationCalendarLegend: null == showReservationCalendarLegend ? _self.showReservationCalendarLegend : showReservationCalendarLegend // ignore: cast_nullable_to_non_nullable
as bool,servicesOrderOption: null == servicesOrderOption ? _self.servicesOrderOption : servicesOrderOption // ignore: cast_nullable_to_non_nullable
as ServicesOrderOption,serviceOrder: null == serviceOrder ? _self.serviceOrder : serviceOrder // ignore: cast_nullable_to_non_nullable
as Map<String, int>,servicePackageOrder: null == servicePackageOrder ? _self.servicePackageOrder : servicePackageOrder // ignore: cast_nullable_to_non_nullable
as Map<String, int>,serviceCounter: null == serviceCounter ? _self.serviceCounter : serviceCounter // ignore: cast_nullable_to_non_nullable
as Map<String, int>,servicePackageCounter: null == servicePackageCounter ? _self.servicePackageCounter : servicePackageCounter // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isCashierModeEnabled: null == isCashierModeEnabled ? _self.isCashierModeEnabled : isCashierModeEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultPaymentMethod: null == defaultPaymentMethod ? _self.defaultPaymentMethod : defaultPaymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,showSupportTeamCard: null == showSupportTeamCard ? _self.showSupportTeamCard : showSupportTeamCard // ignore: cast_nullable_to_non_nullable
as bool,isDarkModeEnabled: null == isDarkModeEnabled ? _self.isDarkModeEnabled : isDarkModeEnabled // ignore: cast_nullable_to_non_nullable
as bool,showDownloadAppCard: null == showDownloadAppCard ? _self.showDownloadAppCard : showDownloadAppCard // ignore: cast_nullable_to_non_nullable
as bool,quickAccessPageFrequency: null == quickAccessPageFrequency ? _self.quickAccessPageFrequency : quickAccessPageFrequency // ignore: cast_nullable_to_non_nullable
as Map<String, int>,quickAccessPageLastVisitedAt: null == quickAccessPageLastVisitedAt ? _self.quickAccessPageLastVisitedAt : quickAccessPageLastVisitedAt // ignore: cast_nullable_to_non_nullable
as Map<String, int>,quickAccessPinnedRoutes: null == quickAccessPinnedRoutes ? _self.quickAccessPinnedRoutes : quickAccessPinnedRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,quickAccessHiddenRoutes: null == quickAccessHiddenRoutes ? _self.quickAccessHiddenRoutes : quickAccessHiddenRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,quickAccessLimit: null == quickAccessLimit ? _self.quickAccessLimit : quickAccessLimit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferences].
extension UserPreferencesPatterns on UserPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferences value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? language,  String dateFormat,  String timeFormat,  double extraFontSize,  bool showReservationCalendarLegend,  ServicesOrderOption servicesOrderOption,  Map<String, int> serviceOrder,  Map<String, int> servicePackageOrder,  Map<String, int> serviceCounter,  Map<String, int> servicePackageCounter,  bool isCashierModeEnabled,  PaymentMethod defaultPaymentMethod,  bool showSupportTeamCard,  bool isDarkModeEnabled,  bool showDownloadAppCard,  Map<String, int> quickAccessPageFrequency,  Map<String, int> quickAccessPageLastVisitedAt,  List<String> quickAccessPinnedRoutes,  List<String> quickAccessHiddenRoutes,  int quickAccessLimit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.language,_that.dateFormat,_that.timeFormat,_that.extraFontSize,_that.showReservationCalendarLegend,_that.servicesOrderOption,_that.serviceOrder,_that.servicePackageOrder,_that.serviceCounter,_that.servicePackageCounter,_that.isCashierModeEnabled,_that.defaultPaymentMethod,_that.showSupportTeamCard,_that.isDarkModeEnabled,_that.showDownloadAppCard,_that.quickAccessPageFrequency,_that.quickAccessPageLastVisitedAt,_that.quickAccessPinnedRoutes,_that.quickAccessHiddenRoutes,_that.quickAccessLimit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? language,  String dateFormat,  String timeFormat,  double extraFontSize,  bool showReservationCalendarLegend,  ServicesOrderOption servicesOrderOption,  Map<String, int> serviceOrder,  Map<String, int> servicePackageOrder,  Map<String, int> serviceCounter,  Map<String, int> servicePackageCounter,  bool isCashierModeEnabled,  PaymentMethod defaultPaymentMethod,  bool showSupportTeamCard,  bool isDarkModeEnabled,  bool showDownloadAppCard,  Map<String, int> quickAccessPageFrequency,  Map<String, int> quickAccessPageLastVisitedAt,  List<String> quickAccessPinnedRoutes,  List<String> quickAccessHiddenRoutes,  int quickAccessLimit)  $default,) {final _that = this;
switch (_that) {
case _UserPreferences():
return $default(_that.language,_that.dateFormat,_that.timeFormat,_that.extraFontSize,_that.showReservationCalendarLegend,_that.servicesOrderOption,_that.serviceOrder,_that.servicePackageOrder,_that.serviceCounter,_that.servicePackageCounter,_that.isCashierModeEnabled,_that.defaultPaymentMethod,_that.showSupportTeamCard,_that.isDarkModeEnabled,_that.showDownloadAppCard,_that.quickAccessPageFrequency,_that.quickAccessPageLastVisitedAt,_that.quickAccessPinnedRoutes,_that.quickAccessHiddenRoutes,_that.quickAccessLimit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? language,  String dateFormat,  String timeFormat,  double extraFontSize,  bool showReservationCalendarLegend,  ServicesOrderOption servicesOrderOption,  Map<String, int> serviceOrder,  Map<String, int> servicePackageOrder,  Map<String, int> serviceCounter,  Map<String, int> servicePackageCounter,  bool isCashierModeEnabled,  PaymentMethod defaultPaymentMethod,  bool showSupportTeamCard,  bool isDarkModeEnabled,  bool showDownloadAppCard,  Map<String, int> quickAccessPageFrequency,  Map<String, int> quickAccessPageLastVisitedAt,  List<String> quickAccessPinnedRoutes,  List<String> quickAccessHiddenRoutes,  int quickAccessLimit)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.language,_that.dateFormat,_that.timeFormat,_that.extraFontSize,_that.showReservationCalendarLegend,_that.servicesOrderOption,_that.serviceOrder,_that.servicePackageOrder,_that.serviceCounter,_that.servicePackageCounter,_that.isCashierModeEnabled,_that.defaultPaymentMethod,_that.showSupportTeamCard,_that.isDarkModeEnabled,_that.showDownloadAppCard,_that.quickAccessPageFrequency,_that.quickAccessPageLastVisitedAt,_that.quickAccessPinnedRoutes,_that.quickAccessHiddenRoutes,_that.quickAccessLimit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserPreferences implements UserPreferences {
  const _UserPreferences({this.language, this.dateFormat = kDefaultDateTimeFormat, this.timeFormat = kDefaultTimeFormat, this.extraFontSize = 0, this.showReservationCalendarLegend = true, this.servicesOrderOption = ServicesOrderOption.mostSelling, final  Map<String, int> serviceOrder = const <String, int>{}, final  Map<String, int> servicePackageOrder = const <String, int>{}, final  Map<String, int> serviceCounter = const <String, int>{}, final  Map<String, int> servicePackageCounter = const <String, int>{}, this.isCashierModeEnabled = false, this.defaultPaymentMethod = PaymentMethod.credit, this.showSupportTeamCard = true, this.isDarkModeEnabled = true, this.showDownloadAppCard = true, final  Map<String, int> quickAccessPageFrequency = const <String, int>{}, final  Map<String, int> quickAccessPageLastVisitedAt = const <String, int>{}, final  List<String> quickAccessPinnedRoutes = const <String>[], final  List<String> quickAccessHiddenRoutes = const <String>[], this.quickAccessLimit = 4}): _serviceOrder = serviceOrder,_servicePackageOrder = servicePackageOrder,_serviceCounter = serviceCounter,_servicePackageCounter = servicePackageCounter,_quickAccessPageFrequency = quickAccessPageFrequency,_quickAccessPageLastVisitedAt = quickAccessPageLastVisitedAt,_quickAccessPinnedRoutes = quickAccessPinnedRoutes,_quickAccessHiddenRoutes = quickAccessHiddenRoutes;
  factory _UserPreferences.fromJson(Map<String, dynamic> json) => _$UserPreferencesFromJson(json);

@override final  String? language;
@override@JsonKey() final  String dateFormat;
@override@JsonKey() final  String timeFormat;
@override@JsonKey() final  double extraFontSize;
@override@JsonKey() final  bool showReservationCalendarLegend;
@override@JsonKey() final  ServicesOrderOption servicesOrderOption;
 final  Map<String, int> _serviceOrder;
@override@JsonKey() Map<String, int> get serviceOrder {
  if (_serviceOrder is EqualUnmodifiableMapView) return _serviceOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_serviceOrder);
}

 final  Map<String, int> _servicePackageOrder;
@override@JsonKey() Map<String, int> get servicePackageOrder {
  if (_servicePackageOrder is EqualUnmodifiableMapView) return _servicePackageOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_servicePackageOrder);
}

 final  Map<String, int> _serviceCounter;
@override@JsonKey() Map<String, int> get serviceCounter {
  if (_serviceCounter is EqualUnmodifiableMapView) return _serviceCounter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_serviceCounter);
}

 final  Map<String, int> _servicePackageCounter;
@override@JsonKey() Map<String, int> get servicePackageCounter {
  if (_servicePackageCounter is EqualUnmodifiableMapView) return _servicePackageCounter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_servicePackageCounter);
}

@override@JsonKey() final  bool isCashierModeEnabled;
@override@JsonKey() final  PaymentMethod defaultPaymentMethod;
@override@JsonKey() final  bool showSupportTeamCard;
@override@JsonKey() final  bool isDarkModeEnabled;
/// Show the card that encourages users to download the app on the web version
@override@JsonKey() final  bool showDownloadAppCard;
/// Tracks how often a route/page is visited for Home quick access ranking.
 final  Map<String, int> _quickAccessPageFrequency;
/// Tracks how often a route/page is visited for Home quick access ranking.
@override@JsonKey() Map<String, int> get quickAccessPageFrequency {
  if (_quickAccessPageFrequency is EqualUnmodifiableMapView) return _quickAccessPageFrequency;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_quickAccessPageFrequency);
}

/// Tracks last-visit epoch milliseconds per route/page for recency boosting.
 final  Map<String, int> _quickAccessPageLastVisitedAt;
/// Tracks last-visit epoch milliseconds per route/page for recency boosting.
@override@JsonKey() Map<String, int> get quickAccessPageLastVisitedAt {
  if (_quickAccessPageLastVisitedAt is EqualUnmodifiableMapView) return _quickAccessPageLastVisitedAt;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_quickAccessPageLastVisitedAt);
}

/// Route names the user has pinned to always appear at the top of Quick
/// Access, in the order they were pinned.
 final  List<String> _quickAccessPinnedRoutes;
/// Route names the user has pinned to always appear at the top of Quick
/// Access, in the order they were pinned.
@override@JsonKey() List<String> get quickAccessPinnedRoutes {
  if (_quickAccessPinnedRoutes is EqualUnmodifiableListView) return _quickAccessPinnedRoutes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quickAccessPinnedRoutes);
}

/// Route names the user has explicitly dismissed from Quick Access.
/// Hidden routes are never shown regardless of their score.
 final  List<String> _quickAccessHiddenRoutes;
/// Route names the user has explicitly dismissed from Quick Access.
/// Hidden routes are never shown regardless of their score.
@override@JsonKey() List<String> get quickAccessHiddenRoutes {
  if (_quickAccessHiddenRoutes is EqualUnmodifiableListView) return _quickAccessHiddenRoutes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quickAccessHiddenRoutes);
}

/// Maximum number of Quick Access buttons shown on the home screen.
@override@JsonKey() final  int quickAccessLimit;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesCopyWith<_UserPreferences> get copyWith => __$UserPreferencesCopyWithImpl<_UserPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferences&&(identical(other.language, language) || other.language == language)&&(identical(other.dateFormat, dateFormat) || other.dateFormat == dateFormat)&&(identical(other.timeFormat, timeFormat) || other.timeFormat == timeFormat)&&(identical(other.extraFontSize, extraFontSize) || other.extraFontSize == extraFontSize)&&(identical(other.showReservationCalendarLegend, showReservationCalendarLegend) || other.showReservationCalendarLegend == showReservationCalendarLegend)&&(identical(other.servicesOrderOption, servicesOrderOption) || other.servicesOrderOption == servicesOrderOption)&&const DeepCollectionEquality().equals(other._serviceOrder, _serviceOrder)&&const DeepCollectionEquality().equals(other._servicePackageOrder, _servicePackageOrder)&&const DeepCollectionEquality().equals(other._serviceCounter, _serviceCounter)&&const DeepCollectionEquality().equals(other._servicePackageCounter, _servicePackageCounter)&&(identical(other.isCashierModeEnabled, isCashierModeEnabled) || other.isCashierModeEnabled == isCashierModeEnabled)&&(identical(other.defaultPaymentMethod, defaultPaymentMethod) || other.defaultPaymentMethod == defaultPaymentMethod)&&(identical(other.showSupportTeamCard, showSupportTeamCard) || other.showSupportTeamCard == showSupportTeamCard)&&(identical(other.isDarkModeEnabled, isDarkModeEnabled) || other.isDarkModeEnabled == isDarkModeEnabled)&&(identical(other.showDownloadAppCard, showDownloadAppCard) || other.showDownloadAppCard == showDownloadAppCard)&&const DeepCollectionEquality().equals(other._quickAccessPageFrequency, _quickAccessPageFrequency)&&const DeepCollectionEquality().equals(other._quickAccessPageLastVisitedAt, _quickAccessPageLastVisitedAt)&&const DeepCollectionEquality().equals(other._quickAccessPinnedRoutes, _quickAccessPinnedRoutes)&&const DeepCollectionEquality().equals(other._quickAccessHiddenRoutes, _quickAccessHiddenRoutes)&&(identical(other.quickAccessLimit, quickAccessLimit) || other.quickAccessLimit == quickAccessLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,language,dateFormat,timeFormat,extraFontSize,showReservationCalendarLegend,servicesOrderOption,const DeepCollectionEquality().hash(_serviceOrder),const DeepCollectionEquality().hash(_servicePackageOrder),const DeepCollectionEquality().hash(_serviceCounter),const DeepCollectionEquality().hash(_servicePackageCounter),isCashierModeEnabled,defaultPaymentMethod,showSupportTeamCard,isDarkModeEnabled,showDownloadAppCard,const DeepCollectionEquality().hash(_quickAccessPageFrequency),const DeepCollectionEquality().hash(_quickAccessPageLastVisitedAt),const DeepCollectionEquality().hash(_quickAccessPinnedRoutes),const DeepCollectionEquality().hash(_quickAccessHiddenRoutes),quickAccessLimit]);

@override
String toString() {
  return 'UserPreferences(language: $language, dateFormat: $dateFormat, timeFormat: $timeFormat, extraFontSize: $extraFontSize, showReservationCalendarLegend: $showReservationCalendarLegend, servicesOrderOption: $servicesOrderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder, serviceCounter: $serviceCounter, servicePackageCounter: $servicePackageCounter, isCashierModeEnabled: $isCashierModeEnabled, defaultPaymentMethod: $defaultPaymentMethod, showSupportTeamCard: $showSupportTeamCard, isDarkModeEnabled: $isDarkModeEnabled, showDownloadAppCard: $showDownloadAppCard, quickAccessPageFrequency: $quickAccessPageFrequency, quickAccessPageLastVisitedAt: $quickAccessPageLastVisitedAt, quickAccessPinnedRoutes: $quickAccessPinnedRoutes, quickAccessHiddenRoutes: $quickAccessHiddenRoutes, quickAccessLimit: $quickAccessLimit)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesCopyWith<$Res> implements $UserPreferencesCopyWith<$Res> {
  factory _$UserPreferencesCopyWith(_UserPreferences value, $Res Function(_UserPreferences) _then) = __$UserPreferencesCopyWithImpl;
@override @useResult
$Res call({
 String? language, String dateFormat, String timeFormat, double extraFontSize, bool showReservationCalendarLegend, ServicesOrderOption servicesOrderOption, Map<String, int> serviceOrder, Map<String, int> servicePackageOrder, Map<String, int> serviceCounter, Map<String, int> servicePackageCounter, bool isCashierModeEnabled, PaymentMethod defaultPaymentMethod, bool showSupportTeamCard, bool isDarkModeEnabled, bool showDownloadAppCard, Map<String, int> quickAccessPageFrequency, Map<String, int> quickAccessPageLastVisitedAt, List<String> quickAccessPinnedRoutes, List<String> quickAccessHiddenRoutes, int quickAccessLimit
});




}
/// @nodoc
class __$UserPreferencesCopyWithImpl<$Res>
    implements _$UserPreferencesCopyWith<$Res> {
  __$UserPreferencesCopyWithImpl(this._self, this._then);

  final _UserPreferences _self;
  final $Res Function(_UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = freezed,Object? dateFormat = null,Object? timeFormat = null,Object? extraFontSize = null,Object? showReservationCalendarLegend = null,Object? servicesOrderOption = null,Object? serviceOrder = null,Object? servicePackageOrder = null,Object? serviceCounter = null,Object? servicePackageCounter = null,Object? isCashierModeEnabled = null,Object? defaultPaymentMethod = null,Object? showSupportTeamCard = null,Object? isDarkModeEnabled = null,Object? showDownloadAppCard = null,Object? quickAccessPageFrequency = null,Object? quickAccessPageLastVisitedAt = null,Object? quickAccessPinnedRoutes = null,Object? quickAccessHiddenRoutes = null,Object? quickAccessLimit = null,}) {
  return _then(_UserPreferences(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,dateFormat: null == dateFormat ? _self.dateFormat : dateFormat // ignore: cast_nullable_to_non_nullable
as String,timeFormat: null == timeFormat ? _self.timeFormat : timeFormat // ignore: cast_nullable_to_non_nullable
as String,extraFontSize: null == extraFontSize ? _self.extraFontSize : extraFontSize // ignore: cast_nullable_to_non_nullable
as double,showReservationCalendarLegend: null == showReservationCalendarLegend ? _self.showReservationCalendarLegend : showReservationCalendarLegend // ignore: cast_nullable_to_non_nullable
as bool,servicesOrderOption: null == servicesOrderOption ? _self.servicesOrderOption : servicesOrderOption // ignore: cast_nullable_to_non_nullable
as ServicesOrderOption,serviceOrder: null == serviceOrder ? _self._serviceOrder : serviceOrder // ignore: cast_nullable_to_non_nullable
as Map<String, int>,servicePackageOrder: null == servicePackageOrder ? _self._servicePackageOrder : servicePackageOrder // ignore: cast_nullable_to_non_nullable
as Map<String, int>,serviceCounter: null == serviceCounter ? _self._serviceCounter : serviceCounter // ignore: cast_nullable_to_non_nullable
as Map<String, int>,servicePackageCounter: null == servicePackageCounter ? _self._servicePackageCounter : servicePackageCounter // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isCashierModeEnabled: null == isCashierModeEnabled ? _self.isCashierModeEnabled : isCashierModeEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultPaymentMethod: null == defaultPaymentMethod ? _self.defaultPaymentMethod : defaultPaymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,showSupportTeamCard: null == showSupportTeamCard ? _self.showSupportTeamCard : showSupportTeamCard // ignore: cast_nullable_to_non_nullable
as bool,isDarkModeEnabled: null == isDarkModeEnabled ? _self.isDarkModeEnabled : isDarkModeEnabled // ignore: cast_nullable_to_non_nullable
as bool,showDownloadAppCard: null == showDownloadAppCard ? _self.showDownloadAppCard : showDownloadAppCard // ignore: cast_nullable_to_non_nullable
as bool,quickAccessPageFrequency: null == quickAccessPageFrequency ? _self._quickAccessPageFrequency : quickAccessPageFrequency // ignore: cast_nullable_to_non_nullable
as Map<String, int>,quickAccessPageLastVisitedAt: null == quickAccessPageLastVisitedAt ? _self._quickAccessPageLastVisitedAt : quickAccessPageLastVisitedAt // ignore: cast_nullable_to_non_nullable
as Map<String, int>,quickAccessPinnedRoutes: null == quickAccessPinnedRoutes ? _self._quickAccessPinnedRoutes : quickAccessPinnedRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,quickAccessHiddenRoutes: null == quickAccessHiddenRoutes ? _self._quickAccessHiddenRoutes : quickAccessHiddenRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,quickAccessLimit: null == quickAccessLimit ? _self.quickAccessLimit : quickAccessLimit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
