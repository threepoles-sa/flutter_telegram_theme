import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {}

class InitLoginEvent extends LoginEvent {
  InitLoginEvent();

  @override
  List<Object?> get props => [];
}

class StartLoginEvent extends LoginEvent {
  final bool isUserSpecialist;
  final String phoneNumber;

  StartLoginEvent({
    required this.isUserSpecialist,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [
        isUserSpecialist,
        phoneNumber,
      ];
}
