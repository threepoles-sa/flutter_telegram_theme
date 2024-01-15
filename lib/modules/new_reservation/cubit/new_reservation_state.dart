part of 'new_reservation_cubit.dart';

class NewReservationState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final DateTime? selectedTime;
  final Specialist? selectedSpecialist;
  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicesPackages;
  final Client? client;
  final bool isDone;
  final RequestOptions? requestOptions;

  final List<Service> availableServices;

  final List<ServicesPackage> availableServicesPackages;

  final List<Specialist> availableSpecialists;

  const NewReservationState({
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.selectedTime,
    this.selectedSpecialist,
    this.selectedServices = const <Service>[],
    this.selectedServicesPackages = const <ServicesPackage>[],
    this.client,
    this.isDone = false,
    this.requestOptions,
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
    RequestOptions? requestOptions,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<Specialist>? availableSpecialists,
  }) => NewReservationState(
      moduleStatus: moduleStatus ?? this.moduleStatus,
      requestStatus: requestStatus ?? this.requestStatus,
      selectedTime: selectedTime ?? this.selectedTime,
      selectedSpecialist: selectedSpecialist ?? this.selectedSpecialist,
      selectedServices: selectedServices ?? this.selectedServices,
      selectedServicesPackages:
          selectedServicesPackages ?? this.selectedServicesPackages,
      client: client ?? this.client,
      isDone: isDone ?? this.isDone,
      requestOptions: requestOptions ?? this.requestOptions,
      availableServices: availableServices ?? this.availableServices,
      availableServicesPackages:
          availableServicesPackages ?? this.availableServicesPackages,
      availableSpecialists: availableSpecialists ?? this.availableSpecialists,
    );

  @override
  List<Object?> get props => <Object?>[
        selectedTime,
        selectedSpecialist,
        selectedServices,
        selectedServicesPackages,
        client,
        isDone,
        requestOptions,
        availableServices,
        availableServicesPackages,
        availableSpecialists,
      ];
}
