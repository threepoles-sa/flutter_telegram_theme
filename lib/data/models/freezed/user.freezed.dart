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
  String? get email => throw _privateConstructorUsedError;
  bool get hasPassword => throw _privateConstructorUsedError;
  bool get isActivated =>
      throw _privateConstructorUsedError; // @Default(true) bool isSpecialist,
// @Default(false) bool isSupervisor,
  bool get canQuickLogin => throw _privateConstructorUsedError;
  UserRole get role => throw _privateConstructorUsedError;
  String? get birthday => throw _privateConstructorUsedError;
  String? get phoneNumber => throw _privateConstructorUsedError;

  /// Average time in minutes.
  int get aveTime => throw _privateConstructorUsedError;
  String? get nationality => throw _privateConstructorUsedError;
  String? get imgUrl => throw _privateConstructorUsedError;

  /// Token
  String? get token => throw _privateConstructorUsedError;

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
      String? email,
      bool hasPassword,
      bool isActivated,
      bool canQuickLogin,
      UserRole role,
      String? birthday,
      String? phoneNumber,
      int aveTime,
      String? nationality,
      String? imgUrl,
      String? token});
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
    Object? email = freezed,
    Object? hasPassword = null,
    Object? isActivated = null,
    Object? canQuickLogin = null,
    Object? role = null,
    Object? birthday = freezed,
    Object? phoneNumber = freezed,
    Object? aveTime = null,
    Object? nationality = freezed,
    Object? imgUrl = freezed,
    Object? token = freezed,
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
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      hasPassword: null == hasPassword
          ? _value.hasPassword
          : hasPassword // ignore: cast_nullable_to_non_nullable
              as bool,
      isActivated: null == isActivated
          ? _value.isActivated
          : isActivated // ignore: cast_nullable_to_non_nullable
              as bool,
      canQuickLogin: null == canQuickLogin
          ? _value.canQuickLogin
          : canQuickLogin // ignore: cast_nullable_to_non_nullable
              as bool,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as UserRole,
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
      token: freezed == token
          ? _value.token
          : token // ignore: cast_nullable_to_non_nullable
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
      String? email,
      bool hasPassword,
      bool isActivated,
      bool canQuickLogin,
      UserRole role,
      String? birthday,
      String? phoneNumber,
      int aveTime,
      String? nationality,
      String? imgUrl,
      String? token});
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
    Object? email = freezed,
    Object? hasPassword = null,
    Object? isActivated = null,
    Object? canQuickLogin = null,
    Object? role = null,
    Object? birthday = freezed,
    Object? phoneNumber = freezed,
    Object? aveTime = null,
    Object? nationality = freezed,
    Object? imgUrl = freezed,
    Object? token = freezed,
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
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      hasPassword: null == hasPassword
          ? _value.hasPassword
          : hasPassword // ignore: cast_nullable_to_non_nullable
              as bool,
      isActivated: null == isActivated
          ? _value.isActivated
          : isActivated // ignore: cast_nullable_to_non_nullable
              as bool,
      canQuickLogin: null == canQuickLogin
          ? _value.canQuickLogin
          : canQuickLogin // ignore: cast_nullable_to_non_nullable
              as bool,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as UserRole,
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
      token: freezed == token
          ? _value.token
          : token // ignore: cast_nullable_to_non_nullable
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
      this.email,
      this.hasPassword = false,
      this.isActivated = true,
      this.canQuickLogin = true,
      this.role = UserRole.specialist,
      this.birthday,
      this.phoneNumber,
      this.aveTime = 0,
      this.nationality,
      this.imgUrl,
      this.token});

  factory _$UserImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserImplFromJson(json);

  @override
  final String name;
  @override
  final String? id;
  @override
  final String? email;
  @override
  @JsonKey()
  final bool hasPassword;
  @override
  @JsonKey()
  final bool isActivated;
// @Default(true) bool isSpecialist,
// @Default(false) bool isSupervisor,
  @override
  @JsonKey()
  final bool canQuickLogin;
  @override
  @JsonKey()
  final UserRole role;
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

  /// Token
  @override
  final String? token;

  @override
  String toString() {
    return 'User(name: $name, id: $id, email: $email, hasPassword: $hasPassword, isActivated: $isActivated, canQuickLogin: $canQuickLogin, role: $role, birthday: $birthday, phoneNumber: $phoneNumber, aveTime: $aveTime, nationality: $nationality, imgUrl: $imgUrl, token: $token)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.hasPassword, hasPassword) ||
                other.hasPassword == hasPassword) &&
            (identical(other.isActivated, isActivated) ||
                other.isActivated == isActivated) &&
            (identical(other.canQuickLogin, canQuickLogin) ||
                other.canQuickLogin == canQuickLogin) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.birthday, birthday) ||
                other.birthday == birthday) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.aveTime, aveTime) || other.aveTime == aveTime) &&
            (identical(other.nationality, nationality) ||
                other.nationality == nationality) &&
            (identical(other.imgUrl, imgUrl) || other.imgUrl == imgUrl) &&
            (identical(other.token, token) || other.token == token));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      name,
      id,
      email,
      hasPassword,
      isActivated,
      canQuickLogin,
      role,
      birthday,
      phoneNumber,
      aveTime,
      nationality,
      imgUrl,
      token);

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
      final String? email,
      final bool hasPassword,
      final bool isActivated,
      final bool canQuickLogin,
      final UserRole role,
      final String? birthday,
      final String? phoneNumber,
      final int aveTime,
      final String? nationality,
      final String? imgUrl,
      final String? token}) = _$UserImpl;

  factory _User.fromJson(Map<String, dynamic> json) = _$UserImpl.fromJson;

  @override
  String get name;
  @override
  String? get id;
  @override
  String? get email;
  @override
  bool get hasPassword;
  @override
  bool get isActivated;
  @override // @Default(true) bool isSpecialist,
// @Default(false) bool isSupervisor,
  bool get canQuickLogin;
  @override
  UserRole get role;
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

  /// Token
  String? get token;
  @override
  @JsonKey(ignore: true)
  _$$UserImplCopyWith<_$UserImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
