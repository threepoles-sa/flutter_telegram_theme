part of 'login_cubit.dart';

class LoginState extends Equatable {
  final RequestStatus loginStatus;
  final UserRole userRole;
  final String phoneNumber;

  bool get isLoading => loginStatus == RequestStatus.loading;

  const LoginState({
    required this.userRole,
    required this.phoneNumber,
    this.loginStatus = RequestStatus.initial,
  });

  const LoginState.empty({
    this.loginStatus = RequestStatus.initial,
    this.userRole = UserRole.admin,
    this.phoneNumber = '',
  });

  LoginState copyWith({
    RequestStatus? loginStatus,
    UserRole? userRole,
    String? phoneNumber,
  }) =>
      LoginState(
        loginStatus: loginStatus ?? this.loginStatus,
        userRole: userRole ?? this.userRole,
        phoneNumber: phoneNumber ?? this.phoneNumber,
      );

  @override
  List<Object?> get props => <Object?>[
        loginStatus,
        userRole,
        phoneNumber,
      ];
}
