part of 'login_cubit.dart';

class LoginState extends Equatable {
  final RequestStatus loginStatus;
  final bool isUserSpecialist;
  final String phoneNumber;

  bool get isLoading => loginStatus == RequestStatus.loading;

  const LoginState({
    required this.isUserSpecialist,
    required this.phoneNumber,
    this.loginStatus = RequestStatus.initial,
  });

  const LoginState.empty({
    this.loginStatus = RequestStatus.initial,
    this.isUserSpecialist = false,
    this.phoneNumber = '',
  });

  LoginState copyWith({
    RequestStatus? loginStatus,
    bool? isUserSpecialist,
    String? phoneNumber,
  }) =>
      LoginState(
        loginStatus: loginStatus ?? this.loginStatus,
        isUserSpecialist: isUserSpecialist ?? this.isUserSpecialist,
        phoneNumber: phoneNumber ?? this.phoneNumber,
      );

  @override
  List<Object?> get props => <Object?>[
        loginStatus,
        isUserSpecialist,
        phoneNumber,
      ];
}
