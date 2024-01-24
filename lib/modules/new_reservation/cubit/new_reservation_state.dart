part of 'new_reservation_cubit.dart';

class NewReservationState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final DateTime selectedTime;
  final User? selectedUser;
  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicesPackages;
  final bool isClintDataEnabled;
  final Client? client;

  /// Is the reservation done or not yet.
  final bool isDone;

  final List<Service> availableServices;

  final List<ServicesPackage> availableServicesPackages;

  final List<User> availableUsers;

  const NewReservationState({
    required this.selectedTime,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.selectedUser,
    this.selectedServices = const <Service>[],
    this.selectedServicesPackages = const <ServicesPackage>[],
    this.client,
    this.isDone = true,
    this.isClintDataEnabled = false,
    this.availableServices = const <Service>[],
    this.availableServicesPackages = const <ServicesPackage>[],
    this.availableUsers = const <User>[],
  });

  NewReservationState copyWith({
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    DateTime? selectedTime,
    User? selectedUser,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicesPackages,
    Client? client,
    bool? isDone,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<User>? availableUsers,
    bool? isClintDataEnabled,
  }) =>
      NewReservationState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        selectedTime: selectedTime ?? this.selectedTime,
        selectedUser: selectedUser ?? this.selectedUser,
        selectedServices: selectedServices ?? this.selectedServices,
        selectedServicesPackages:
            selectedServicesPackages ?? this.selectedServicesPackages,
        client: client ?? this.client,
        isDone: isDone ?? this.isDone,
        availableServices: availableServices ?? this.availableServices,
        availableServicesPackages:
            availableServicesPackages ?? this.availableServicesPackages,
        availableUsers: availableUsers ?? this.availableUsers,
        isClintDataEnabled: isClintDataEnabled ?? this.isClintDataEnabled,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        requestStatus,
        selectedTime,
        selectedUser,
        selectedServices,
        selectedServicesPackages,
        client,
        isDone,
        isClintDataEnabled,
        availableServices,
        availableServicesPackages,
        availableUsers,
      ];
}
