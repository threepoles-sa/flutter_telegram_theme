part of 'login_bloc.dart';

abstract class LoginEvent extends Equatable {}

class InitLoginEvent extends LoginEvent {
  InitLoginEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class StartLoginEvent extends LoginEvent {
  final String phoneNumber;

  StartLoginEvent({
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => <Object?>[
        phoneNumber,
      ];
}

class ChangeAccountTypeEvent extends LoginEvent {
  final bool isUserSpecialist;

  ChangeAccountTypeEvent({
    required this.isUserSpecialist,
  });

  @override
  List<Object?> get props => <Object?>[
        isUserSpecialist,
      ];
}
