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

  @override
  List<Object?> get props => [
        loginStatus,
        isUserSpecialist,
        phoneNumber,
      ];
}
