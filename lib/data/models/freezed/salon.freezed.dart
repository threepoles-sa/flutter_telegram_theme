// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../salon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Salon _$SalonFromJson(Map<String, dynamic> json) {
  return _Salon.fromJson(json);
}

/// @nodoc
mixin _$Salon {
  String get name => throw _privateConstructorUsedError;
  List<String> get specialists => throw _privateConstructorUsedError;
  List<String> get services => throw _privateConstructorUsedError;
  List<String> get servicesPackages => throw _privateConstructorUsedError;
  List<WeekDay> get weekDays => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;
  SalonStatus get status => throw _privateConstructorUsedError;
  String? get imagePath => throw _privateConstructorUsedError;
  String? get commercialRegisterUrl => throw _privateConstructorUsedError;
  PlaceGeometry? get placeGeometry => throw _privateConstructorUsedError;
  SubscriptionRecord? get subscription => throw _privateConstructorUsedError;

  /// Serializes this Salon to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SalonCopyWith<Salon> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SalonCopyWith<$Res> {
  factory $SalonCopyWith(Salon value, $Res Function(Salon) then) =
      _$SalonCopyWithImpl<$Res, Salon>;
  @useResult
  $Res call(
      {String name,
      List<String> specialists,
      List<String> services,
      List<String> servicesPackages,
      List<WeekDay> weekDays,
      String? id,
      SalonStatus status,
      String? imagePath,
      String? commercialRegisterUrl,
      PlaceGeometry? placeGeometry,
      SubscriptionRecord? subscription});

  $PlaceGeometryCopyWith<$Res>? get placeGeometry;
  $SubscriptionRecordCopyWith<$Res>? get subscription;
}

/// @nodoc
class _$SalonCopyWithImpl<$Res, $Val extends Salon>
    implements $SalonCopyWith<$Res> {
  _$SalonCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? specialists = null,
    Object? services = null,
    Object? servicesPackages = null,
    Object? weekDays = null,
    Object? id = freezed,
    Object? status = null,
    Object? imagePath = freezed,
    Object? commercialRegisterUrl = freezed,
    Object? placeGeometry = freezed,
    Object? subscription = freezed,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      specialists: null == specialists
          ? _value.specialists
          : specialists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      services: null == services
          ? _value.services
          : services // ignore: cast_nullable_to_non_nullable
              as List<String>,
      servicesPackages: null == servicesPackages
          ? _value.servicesPackages
          : servicesPackages // ignore: cast_nullable_to_non_nullable
              as List<String>,
      weekDays: null == weekDays
          ? _value.weekDays
          : weekDays // ignore: cast_nullable_to_non_nullable
              as List<WeekDay>,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as SalonStatus,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      commercialRegisterUrl: freezed == commercialRegisterUrl
          ? _value.commercialRegisterUrl
          : commercialRegisterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      placeGeometry: freezed == placeGeometry
          ? _value.placeGeometry
          : placeGeometry // ignore: cast_nullable_to_non_nullable
              as PlaceGeometry?,
      subscription: freezed == subscription
          ? _value.subscription
          : subscription // ignore: cast_nullable_to_non_nullable
              as SubscriptionRecord?,
    ) as $Val);
  }

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaceGeometryCopyWith<$Res>? get placeGeometry {
    if (_value.placeGeometry == null) {
      return null;
    }

    return $PlaceGeometryCopyWith<$Res>(_value.placeGeometry!, (value) {
      return _then(_value.copyWith(placeGeometry: value) as $Val);
    });
  }

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SubscriptionRecordCopyWith<$Res>? get subscription {
    if (_value.subscription == null) {
      return null;
    }

    return $SubscriptionRecordCopyWith<$Res>(_value.subscription!, (value) {
      return _then(_value.copyWith(subscription: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SalonImplCopyWith<$Res> implements $SalonCopyWith<$Res> {
  factory _$$SalonImplCopyWith(
          _$SalonImpl value, $Res Function(_$SalonImpl) then) =
      __$$SalonImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      List<String> specialists,
      List<String> services,
      List<String> servicesPackages,
      List<WeekDay> weekDays,
      String? id,
      SalonStatus status,
      String? imagePath,
      String? commercialRegisterUrl,
      PlaceGeometry? placeGeometry,
      SubscriptionRecord? subscription});

  @override
  $PlaceGeometryCopyWith<$Res>? get placeGeometry;
  @override
  $SubscriptionRecordCopyWith<$Res>? get subscription;
}

/// @nodoc
class __$$SalonImplCopyWithImpl<$Res>
    extends _$SalonCopyWithImpl<$Res, _$SalonImpl>
    implements _$$SalonImplCopyWith<$Res> {
  __$$SalonImplCopyWithImpl(
      _$SalonImpl _value, $Res Function(_$SalonImpl) _then)
      : super(_value, _then);

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? specialists = null,
    Object? services = null,
    Object? servicesPackages = null,
    Object? weekDays = null,
    Object? id = freezed,
    Object? status = null,
    Object? imagePath = freezed,
    Object? commercialRegisterUrl = freezed,
    Object? placeGeometry = freezed,
    Object? subscription = freezed,
  }) {
    return _then(_$SalonImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      specialists: null == specialists
          ? _value._specialists
          : specialists // ignore: cast_nullable_to_non_nullable
              as List<String>,
      services: null == services
          ? _value._services
          : services // ignore: cast_nullable_to_non_nullable
              as List<String>,
      servicesPackages: null == servicesPackages
          ? _value._servicesPackages
          : servicesPackages // ignore: cast_nullable_to_non_nullable
              as List<String>,
      weekDays: null == weekDays
          ? _value._weekDays
          : weekDays // ignore: cast_nullable_to_non_nullable
              as List<WeekDay>,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as SalonStatus,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      commercialRegisterUrl: freezed == commercialRegisterUrl
          ? _value.commercialRegisterUrl
          : commercialRegisterUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      placeGeometry: freezed == placeGeometry
          ? _value.placeGeometry
          : placeGeometry // ignore: cast_nullable_to_non_nullable
              as PlaceGeometry?,
      subscription: freezed == subscription
          ? _value.subscription
          : subscription // ignore: cast_nullable_to_non_nullable
              as SubscriptionRecord?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SalonImpl extends _Salon {
  const _$SalonImpl(
      {required this.name,
      required final List<String> specialists,
      required final List<String> services,
      required final List<String> servicesPackages,
      required final List<WeekDay> weekDays,
      this.id,
      this.status = SalonStatus.demo,
      this.imagePath,
      this.commercialRegisterUrl,
      this.placeGeometry,
      this.subscription})
      : _specialists = specialists,
        _services = services,
        _servicesPackages = servicesPackages,
        _weekDays = weekDays,
        super._();

  factory _$SalonImpl.fromJson(Map<String, dynamic> json) =>
      _$$SalonImplFromJson(json);

  @override
  final String name;
  final List<String> _specialists;
  @override
  List<String> get specialists {
    if (_specialists is EqualUnmodifiableListView) return _specialists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_specialists);
  }

  final List<String> _services;
  @override
  List<String> get services {
    if (_services is EqualUnmodifiableListView) return _services;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_services);
  }

  final List<String> _servicesPackages;
  @override
  List<String> get servicesPackages {
    if (_servicesPackages is EqualUnmodifiableListView)
      return _servicesPackages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_servicesPackages);
  }

  final List<WeekDay> _weekDays;
  @override
  List<WeekDay> get weekDays {
    if (_weekDays is EqualUnmodifiableListView) return _weekDays;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_weekDays);
  }

  @override
  final String? id;
  @override
  @JsonKey()
  final SalonStatus status;
  @override
  final String? imagePath;
  @override
  final String? commercialRegisterUrl;
  @override
  final PlaceGeometry? placeGeometry;
  @override
  final SubscriptionRecord? subscription;

  @override
  String toString() {
    return 'Salon(name: $name, specialists: $specialists, services: $services, servicesPackages: $servicesPackages, weekDays: $weekDays, id: $id, status: $status, imagePath: $imagePath, commercialRegisterUrl: $commercialRegisterUrl, placeGeometry: $placeGeometry, subscription: $subscription)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SalonImpl &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality()
                .equals(other._specialists, _specialists) &&
            const DeepCollectionEquality().equals(other._services, _services) &&
            const DeepCollectionEquality()
                .equals(other._servicesPackages, _servicesPackages) &&
            const DeepCollectionEquality().equals(other._weekDays, _weekDays) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.commercialRegisterUrl, commercialRegisterUrl) ||
                other.commercialRegisterUrl == commercialRegisterUrl) &&
            (identical(other.placeGeometry, placeGeometry) ||
                other.placeGeometry == placeGeometry) &&
            (identical(other.subscription, subscription) ||
                other.subscription == subscription));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      name,
      const DeepCollectionEquality().hash(_specialists),
      const DeepCollectionEquality().hash(_services),
      const DeepCollectionEquality().hash(_servicesPackages),
      const DeepCollectionEquality().hash(_weekDays),
      id,
      status,
      imagePath,
      commercialRegisterUrl,
      placeGeometry,
      subscription);

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SalonImplCopyWith<_$SalonImpl> get copyWith =>
      __$$SalonImplCopyWithImpl<_$SalonImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SalonImplToJson(
      this,
    );
  }
}

abstract class _Salon extends Salon {
  const factory _Salon(
      {required final String name,
      required final List<String> specialists,
      required final List<String> services,
      required final List<String> servicesPackages,
      required final List<WeekDay> weekDays,
      final String? id,
      final SalonStatus status,
      final String? imagePath,
      final String? commercialRegisterUrl,
      final PlaceGeometry? placeGeometry,
      final SubscriptionRecord? subscription}) = _$SalonImpl;
  const _Salon._() : super._();

  factory _Salon.fromJson(Map<String, dynamic> json) = _$SalonImpl.fromJson;

  @override
  String get name;
  @override
  List<String> get specialists;
  @override
  List<String> get services;
  @override
  List<String> get servicesPackages;
  @override
  List<WeekDay> get weekDays;
  @override
  String? get id;
  @override
  SalonStatus get status;
  @override
  String? get imagePath;
  @override
  String? get commercialRegisterUrl;
  @override
  PlaceGeometry? get placeGeometry;
  @override
  SubscriptionRecord? get subscription;

  /// Create a copy of Salon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SalonImplCopyWith<_$SalonImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
