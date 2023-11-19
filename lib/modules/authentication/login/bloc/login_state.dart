import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final LoginStatus loginStatus;
  final bool isUserSpecialist;
  final String phoneNumber;

  bool get isLoading => loginStatus == LoginStatus.loading;

  const LoginState({
    this.loginStatus = LoginStatus.initial,
    required this.isUserSpecialist,
    required this.phoneNumber,
  });

  const LoginState.empty({
    this.loginStatus = LoginStatus.initial,
    this.isUserSpecialist = false,
    this.phoneNumber = '',
  });

  LoginState copyWith({
    LoginStatus? loginStatus,
    bool? isUserSpecialist,
    String? phoneNumber,
  }) {
    return LoginState(
      loginStatus: loginStatus ?? this.loginStatus,
      isUserSpecialist: isUserSpecialist ?? this.isUserSpecialist,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  @override
  List<Object?> get props => [
        loginStatus,
        isUserSpecialist,
        phoneNumber,
      ];
}
