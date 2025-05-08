part of 'new_reservation_cubit.dart';

class NewReservationState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final DateTime selectedTime;
  final String? selectedSpecialistId;
  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicesPackages;
  final bool isClintDataEnabled;
  final Client? client;

  final Country selectedCountry;

  /// Is the reservation done or not yet.
  final bool isDone;

  final List<Service> availableServices;

  final List<ServicesPackage> availableServicesPackages;

  final List<User> availableUsers;
  final Reservation? reservation;
  final List<Client> clients;

  const NewReservationState({
    required this.selectedTime,
    required this.selectedCountry,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.selectedSpecialistId,
    this.selectedServices = const <Service>[],
    this.selectedServicesPackages = const <ServicesPackage>[],
    this.client,
    this.isDone = true,
    this.isClintDataEnabled = false,
    this.availableServices = const <Service>[],
    this.availableServicesPackages = const <ServicesPackage>[],
    this.availableUsers = const <User>[],
    this.reservation,
    this.clients = const <Client>[],
  });

  NewReservationState copyWith({
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    DateTime? selectedTime,
    String? selectedSpecialistId,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicesPackages,
    Client? client,
    bool? isDone,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<User>? availableUsers,
    bool? isClintDataEnabled,
    Reservation? reservation,
    Country? selectedCountry,
    List<Client>? clients,
  }) =>
      NewReservationState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        selectedTime: selectedTime ?? this.selectedTime,
        selectedSpecialistId: selectedSpecialistId ?? this.selectedSpecialistId,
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
        reservation: reservation ?? this.reservation,
        selectedCountry: selectedCountry ?? this.selectedCountry,
        clients: clients ?? this.clients,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        requestStatus,
        selectedTime,
        selectedSpecialistId,
        selectedServices,
        selectedServicesPackages,
        client,
        isDone,
        isClintDataEnabled,
        availableServices,
        availableServicesPackages,
        availableUsers,
        reservation,
        selectedCountry,
        clients,
      ];
}
