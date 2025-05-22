part of 'login_cubit.dart';

class LoginState extends Equatable {
  final RequestStatus loginStatus;
  final String phoneNumber;
  final Country selectedCountry;

  bool get isLoading => loginStatus == RequestStatus.loading;
  const LoginState({
    required this.phoneNumber,
    required this.selectedCountry,
    this.loginStatus = RequestStatus.initial,
  });

  const LoginState.empty({
    required this.selectedCountry,
    this.loginStatus = RequestStatus.initial,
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
        phoneNumber: phoneNumber ?? this.phoneNumber,
        selectedCountry: selectedCountry ?? this.selectedCountry,
      );

  @override
  List<Object?> get props => <Object?>[
        loginStatus,
        phoneNumber,
        selectedCountry,
      ];
}
