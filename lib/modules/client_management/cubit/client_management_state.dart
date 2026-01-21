part of 'client_management_cubit.dart';

class ClientManagementState extends Equatable {
  final QueryList<Client> clients;
  final RequestStatus requestStatus;
  final String? nameQuery;
  final String? phoneQuery;

  const ClientManagementState({
    this.clients = const QueryList<Client>(data: <Client>[]),
    this.requestStatus = RequestStatus.initial,
    this.nameQuery,
    this.phoneQuery,
  });

  ClientManagementState copyWith({
    QueryList<Client>? clients,
    RequestStatus? requestStatus,
    String? nameQuery,
    String? phoneQuery,
  }) => ClientManagementState(
    clients: clients ?? this.clients,
    requestStatus: requestStatus ?? this.requestStatus,
    nameQuery: nameQuery ?? this.nameQuery,
    phoneQuery: phoneQuery ?? this.phoneQuery,
  );

  @override
  List<Object?> get props => <Object?>[
    clients,
    requestStatus,
    nameQuery,
    phoneQuery,
  ];
}
