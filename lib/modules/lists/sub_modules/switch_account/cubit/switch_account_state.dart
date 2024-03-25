part of 'switch_account_cubit.dart';

class SwitchAccountState extends Equatable {
  final List<User> users;
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;

  final String? phoneNumber;

  const SwitchAccountState({
    this.users = const <User>[],
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.phoneNumber,
  });

  SwitchAccountState copyWith({
    List<User>? users,
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    String? phoneNumber,
  }) =>
      SwitchAccountState(
        users: users ?? this.users,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        phoneNumber: phoneNumber ?? this.phoneNumber,
      );

  @override
  List<Object?> get props => <Object?>[
        users,
        moduleStatus,
        requestStatus,
        isUserSpecialist,
        phoneNumber,
      ];
}
