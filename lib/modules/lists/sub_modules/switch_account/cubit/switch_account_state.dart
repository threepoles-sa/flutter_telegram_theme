part of 'switch_account_cubit.dart';

class SwitchAccountState extends Equatable {
  final List<User> users;
  final RequestStatus requestStatus;

  const SwitchAccountState({
    this.users = const <User>[],
    this.requestStatus = RequestStatus.initial,
  });

  SwitchAccountState copyWith({
    List<User>? users,
    RequestStatus? requestStatus,
  }) =>
      SwitchAccountState(
        users: users ?? this.users,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object> get props => <Object>[
        users,
        requestStatus,
      ];
}
