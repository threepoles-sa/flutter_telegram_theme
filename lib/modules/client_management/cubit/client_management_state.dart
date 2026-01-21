part of 'client_management_cubit.dart';

class ClientManagementState extends Equatable {
  final List<Client> clients;
  final RequestStatus requestStatus;

  const ClientManagementState({
    this.clients = const <Client>[],
    this.requestStatus = RequestStatus.initial,
  });

  ClientManagementState copyWith({
    List<Client>? clients,
    RequestStatus? requestStatus,
  }) => ClientManagementState(
    clients: clients ?? this.clients,
    requestStatus: requestStatus ?? this.requestStatus,
  );

  @override
  List<Object?> get props => <Object?>[clients, requestStatus];
}
