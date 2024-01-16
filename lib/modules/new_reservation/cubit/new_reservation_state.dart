part of 'new_reservation_cubit.dart';

class NewReservationState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final DateTime selectedTime;
  final Specialist? selectedSpecialist;
  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicesPackages;
  final bool isCustomerDataEnabled;
  final Client? client;

  /// Is the reservation done or not yet.
  final bool isDone;

  final List<Service> availableServices;

  final List<ServicesPackage> availableServicesPackages;

  final List<Specialist> availableSpecialists;

  const NewReservationState({
    required this.selectedTime,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.selectedSpecialist,
    this.selectedServices = const <Service>[],
    this.selectedServicesPackages = const <ServicesPackage>[],
    this.client,
    this.isDone = false,
    this.isCustomerDataEnabled = false,
    this.availableServices = const <Service>[],
    this.availableServicesPackages = const <ServicesPackage>[],
    this.availableSpecialists = const <Specialist>[],
  });

  NewReservationState copyWith({
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    DateTime? selectedTime,
    Specialist? selectedSpecialist,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicesPackages,
    Client? client,
    bool? isDone,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<Specialist>? availableSpecialists,
    bool? isCustomerDataEnabled,
  }) =>
      NewReservationState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        selectedTime: selectedTime ?? this.selectedTime,
        selectedSpecialist: selectedSpecialist ?? this.selectedSpecialist,
        selectedServices: selectedServices ?? this.selectedServices,
        selectedServicesPackages:
            selectedServicesPackages ?? this.selectedServicesPackages,
        client: client ?? this.client,
        isDone: isDone ?? this.isDone,
        availableServices: availableServices ?? this.availableServices,
        availableServicesPackages:
            availableServicesPackages ?? this.availableServicesPackages,
        availableSpecialists: availableSpecialists ?? this.availableSpecialists,
        isCustomerDataEnabled:
            isCustomerDataEnabled ?? this.isCustomerDataEnabled,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        requestStatus,
        selectedTime,
        selectedSpecialist,
        selectedServices,
        selectedServicesPackages,
        client,
        isDone,
        isCustomerDataEnabled,
        availableServices,
        availableServicesPackages,
        availableSpecialists,
      ];
}
