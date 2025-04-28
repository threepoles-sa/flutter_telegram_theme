part of 'login_cubit.dart';

class LoginState extends Equatable {
  final RequestStatus loginStatus;
  final UserRole userRole;
  final String phoneNumber;
  final Country selectedCountry;

  bool get isLoading => loginStatus == RequestStatus.loading;
  const LoginState({
    required this.userRole,
    required this.phoneNumber,
    required this.selectedCountry,
    this.loginStatus = RequestStatus.initial,
  });

  const LoginState.empty({
    required this.selectedCountry,
    this.loginStatus = RequestStatus.initial,
    this.userRole = UserRole.admin,
    this.phoneNumber = '',
  });

  LoginState copyWith({
    RequestStatus? loginStatus,
    UserRole? userRole,
    String? phoneNumber,
    Country? selectedCountry,
  }) =>
      LoginState(
        loginStatus: loginStatus ?? this.loginStatus,
        userRole: userRole ?? this.userRole,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        selectedCountry: selectedCountry ?? this.selectedCountry,
      );

  @override
  List<Object?> get props => <Object?>[
        loginStatus,
        userRole,
        phoneNumber,
        selectedCountry,
      ];
}
