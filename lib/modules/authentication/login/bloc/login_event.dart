import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {}

class InitLoginEvent extends LoginEvent {
  InitLoginEvent();

  @override
  List<Object?> get props => [];
}

class StartLoginEvent extends LoginEvent {
  final String phoneNumber;

  StartLoginEvent({
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [
        phoneNumber,
      ];
}

class ChangeAccountTypeEvent extends LoginEvent {
  final bool isUserSpecialist;

  ChangeAccountTypeEvent({
    required this.isUserSpecialist,
  });

  @override
  List<Object?> get props => [
        isUserSpecialist,
      ];
}
