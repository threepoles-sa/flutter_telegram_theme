part of 'client_management_cubit.dart';

class ClientManagementState extends Equatable {
  final QueryList<Client> clients;
  final RequestStatus requestStatus;
  final RequestStatus searchRequestStatus;
  final String? nameQuery;
  final String? phoneQuery;

  const ClientManagementState({
    this.clients = const QueryList<Client>(data: <Client>[]),
    this.requestStatus = RequestStatus.initial,
    this.searchRequestStatus = RequestStatus.initial,
    this.nameQuery,
    this.phoneQuery,
  });

  ClientManagementState copyWith({
    QueryList<Client>? clients,
    RequestStatus? requestStatus,
    RequestStatus? searchRequestStatus,
    String? nameQuery,
    String? phoneQuery,
    bool clearNameQuery = false,
    bool clearPhoneQuery = false,
  }) => ClientManagementState(
    clients: clients ?? this.clients,
    requestStatus: requestStatus ?? this.requestStatus,
    searchRequestStatus: searchRequestStatus ?? this.searchRequestStatus,
    nameQuery: clearNameQuery ? null : (nameQuery ?? this.nameQuery),
    phoneQuery: clearPhoneQuery ? null : (phoneQuery ?? this.phoneQuery),
  );

  @override
  List<Object?> get props => <Object?>[
    clients,
    requestStatus,
    searchRequestStatus,
    nameQuery,
    phoneQuery,
  ];
}
