// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

User _$UserFromJson(Map<String, dynamic> json) {
  return _User.fromJson(json);
}

/// @nodoc
mixin _$User {
  String get name => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;
  String? get salonId => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get password => throw _privateConstructorUsedError;
  bool get isSpecialist => throw _privateConstructorUsedError;
  bool get isActivated => throw _privateConstructorUsedError;
  bool get isSupervisor => throw _privateConstructorUsedError;

  /// Enable account switch.
  bool get canSwitch => throw _privateConstructorUsedError;
  bool get canQuickLogin => throw _privateConstructorUsedError;
  String? get birthday => throw _privateConstructorUsedError;
  String? get phoneNumber => throw _privateConstructorUsedError;

  /// Average time in minutes.
  int get aveTime => throw _privateConstructorUsedError;
  String? get nationality => throw _privateConstructorUsedError;
  String? get imgUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserCopyWith<User> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserCopyWith<$Res> {
  factory $UserCopyWith(User value, $Res Function(User) then) =
      _$UserCopyWithImpl<$Res, User>;
  @useResult
  $Res call(
      {String name,
      String? id,
      String? salonId,
      String? email,
      String? password,
      bool isSpecialist,
      bool isActivated,
      bool isSupervisor,
      bool canSwitch,
      bool canQuickLogin,
      String? birthday,
      String? phoneNumber,
      int aveTime,
      String? nationality,
      String? imgUrl});
}

/// @nodoc
class _$UserCopyWithImpl<$Res, $Val extends User>
    implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? id = freezed,
    Object? salonId = freezed,
    Object? email = freezed,
    Object? password = freezed,
    Object? isSpecialist = null,
    Object? isActivated = null,
    Object? isSupervisor = null,
    Object? canSwitch = null,
    Object? canQuickLogin = null,
    Object? birthday = freezed,
    Object? phoneNumber = freezed,
    Object? aveTime = null,
    Object? nationality = freezed,
    Object? imgUrl = freezed,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      salonId: freezed == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      password: freezed == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String?,
      isSpecialist: null == isSpecialist
          ? _value.isSpecialist
          : isSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isActivated: null == isActivated
          ? _value.isActivated
          : isActivated // ignore: cast_nullable_to_non_nullable
              as bool,
      isSupervisor: null == isSupervisor
          ? _value.isSupervisor
          : isSupervisor // ignore: cast_nullable_to_non_nullable
              as bool,
      canSwitch: null == canSwitch
          ? _value.canSwitch
          : canSwitch // ignore: cast_nullable_to_non_nullable
              as bool,
      canQuickLogin: null == canQuickLogin
          ? _value.canQuickLogin
          : canQuickLogin // ignore: cast_nullable_to_non_nullable
              as bool,
      birthday: freezed == birthday
          ? _value.birthday
          : birthday // ignore: cast_nullable_to_non_nullable
              as String?,
      phoneNumber: freezed == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      aveTime: null == aveTime
          ? _value.aveTime
          : aveTime // ignore: cast_nullable_to_non_nullable
              as int,
      nationality: freezed == nationality
          ? _value.nationality
          : nationality // ignore: cast_nullable_to_non_nullable
              as String?,
      imgUrl: freezed == imgUrl
          ? _value.imgUrl
          : imgUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserImplCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$$UserImplCopyWith(
          _$UserImpl value, $Res Function(_$UserImpl) then) =
      __$$UserImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String? id,
      String? salonId,
      String? email,
      String? password,
      bool isSpecialist,
      bool isActivated,
      bool isSupervisor,
      bool canSwitch,
      bool canQuickLogin,
      String? birthday,
      String? phoneNumber,
      int aveTime,
      String? nationality,
      String? imgUrl});
}

/// @nodoc
class __$$UserImplCopyWithImpl<$Res>
    extends _$UserCopyWithImpl<$Res, _$UserImpl>
    implements _$$UserImplCopyWith<$Res> {
  __$$UserImplCopyWithImpl(_$UserImpl _value, $Res Function(_$UserImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? id = freezed,
    Object? salonId = freezed,
    Object? email = freezed,
    Object? password = freezed,
    Object? isSpecialist = null,
    Object? isActivated = null,
    Object? isSupervisor = null,
    Object? canSwitch = null,
    Object? canQuickLogin = null,
    Object? birthday = freezed,
    Object? phoneNumber = freezed,
    Object? aveTime = null,
    Object? nationality = freezed,
    Object? imgUrl = freezed,
  }) {
    return _then(_$UserImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      salonId: freezed == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      password: freezed == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String?,
      isSpecialist: null == isSpecialist
          ? _value.isSpecialist
          : isSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isActivated: null == isActivated
          ? _value.isActivated
          : isActivated // ignore: cast_nullable_to_non_nullable
              as bool,
      isSupervisor: null == isSupervisor
          ? _value.isSupervisor
          : isSupervisor // ignore: cast_nullable_to_non_nullable
              as bool,
      canSwitch: null == canSwitch
          ? _value.canSwitch
          : canSwitch // ignore: cast_nullable_to_non_nullable
              as bool,
      canQuickLogin: null == canQuickLogin
          ? _value.canQuickLogin
          : canQuickLogin // ignore: cast_nullable_to_non_nullable
              as bool,
      birthday: freezed == birthday
          ? _value.birthday
          : birthday // ignore: cast_nullable_to_non_nullable
              as String?,
      phoneNumber: freezed == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      aveTime: null == aveTime
          ? _value.aveTime
          : aveTime // ignore: cast_nullable_to_non_nullable
              as int,
      nationality: freezed == nationality
          ? _value.nationality
          : nationality // ignore: cast_nullable_to_non_nullable
              as String?,
      imgUrl: freezed == imgUrl
          ? _value.imgUrl
          : imgUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserImpl implements _User {
  const _$UserImpl(
      {required this.name,
      this.id,
      this.salonId,
      this.email,
      this.password,
      this.isSpecialist = true,
      this.isActivated = true,
      this.isSupervisor = false,
      this.canSwitch = false,
      this.canQuickLogin = true,
      this.birthday,
      this.phoneNumber,
      this.aveTime = 0,
      this.nationality,
      this.imgUrl});

  factory _$UserImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserImplFromJson(json);

  @override
  final String name;
  @override
  final String? id;
  @override
  final String? salonId;
  @override
  final String? email;
  @override
  final String? password;
  @override
  @JsonKey()
  final bool isSpecialist;
  @override
  @JsonKey()
  final bool isActivated;
  @override
  @JsonKey()
  final bool isSupervisor;

  /// Enable account switch.
  @override
  @JsonKey()
  final bool canSwitch;
  @override
  @JsonKey()
  final bool canQuickLogin;
  @override
  final String? birthday;
  @override
  final String? phoneNumber;

  /// Average time in minutes.
  @override
  @JsonKey()
  final int aveTime;
  @override
  final String? nationality;
  @override
  final String? imgUrl;

  @override
  String toString() {
    return 'User(name: $name, id: $id, salonId: $salonId, email: $email, password: $password, isSpecialist: $isSpecialist, isActivated: $isActivated, isSupervisor: $isSupervisor, canSwitch: $canSwitch, canQuickLogin: $canQuickLogin, birthday: $birthday, phoneNumber: $phoneNumber, aveTime: $aveTime, nationality: $nationality, imgUrl: $imgUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.salonId, salonId) || other.salonId == salonId) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.isSpecialist, isSpecialist) ||
                other.isSpecialist == isSpecialist) &&
            (identical(other.isActivated, isActivated) ||
                other.isActivated == isActivated) &&
            (identical(other.isSupervisor, isSupervisor) ||
                other.isSupervisor == isSupervisor) &&
            (identical(other.canSwitch, canSwitch) ||
                other.canSwitch == canSwitch) &&
            (identical(other.canQuickLogin, canQuickLogin) ||
                other.canQuickLogin == canQuickLogin) &&
            (identical(other.birthday, birthday) ||
                other.birthday == birthday) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.aveTime, aveTime) || other.aveTime == aveTime) &&
            (identical(other.nationality, nationality) ||
                other.nationality == nationality) &&
            (identical(other.imgUrl, imgUrl) || other.imgUrl == imgUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      name,
      id,
      salonId,
      email,
      password,
      isSpecialist,
      isActivated,
      isSupervisor,
      canSwitch,
      canQuickLogin,
      birthday,
      phoneNumber,
      aveTime,
      nationality,
      imgUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserImplCopyWith<_$UserImpl> get copyWith =>
      __$$UserImplCopyWithImpl<_$UserImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserImplToJson(
      this,
    );
  }
}

abstract class _User implements User {
  const factory _User(
      {required final String name,
      final String? id,
      final String? salonId,
      final String? email,
      final String? password,
      final bool isSpecialist,
      final bool isActivated,
      final bool isSupervisor,
      final bool canSwitch,
      final bool canQuickLogin,
      final String? birthday,
      final String? phoneNumber,
      final int aveTime,
      final String? nationality,
      final String? imgUrl}) = _$UserImpl;

  factory _User.fromJson(Map<String, dynamic> json) = _$UserImpl.fromJson;

  @override
  String get name;
  @override
  String? get id;
  @override
  String? get salonId;
  @override
  String? get email;
  @override
  String? get password;
  @override
  bool get isSpecialist;
  @override
  bool get isActivated;
  @override
  bool get isSupervisor;
  @override

  /// Enable account switch.
  bool get canSwitch;
  @override
  bool get canQuickLogin;
  @override
  String? get birthday;
  @override
  String? get phoneNumber;
  @override

  /// Average time in minutes.
  int get aveTime;
  @override
  String? get nationality;
  @override
  String? get imgUrl;
  @override
  @JsonKey(ignore: true)
  _$$UserImplCopyWith<_$UserImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
