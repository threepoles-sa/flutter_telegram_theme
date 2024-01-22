part of 'services_management_cubit.dart';

class ServicesManagementState extends Equatable {
  final int tabIndex;

  final List<ServiceType> serviceTypes;

  /// The list of available service types not selected yet.
  final List<ServiceType> availableServiceTypes;

  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicePackages;

  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;

  const ServicesManagementState({
    required this.serviceTypes,
    required this.availableServiceTypes,
    required this.selectedServices,
    required this.selectedServicePackages,
    this.requestStatus = RequestStatus.initial,
    this.moduleStatus = RequestStatus.initial,
    this.tabIndex = 0,
  });

  ServicesManagementState copyWith({
    int? tabIndex,
    List<ServiceType>? serviceTypes,
    List<ServiceType>? availableServiceTypes,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicePackages,
    RequestStatus? requestStatus,
    RequestStatus? moduleStatus,
  }) =>
      ServicesManagementState(
        tabIndex: tabIndex ?? this.tabIndex,
        serviceTypes: serviceTypes ?? this.serviceTypes,
        availableServiceTypes:
            availableServiceTypes ?? this.availableServiceTypes,
        selectedServices: selectedServices ?? this.selectedServices,
        selectedServicePackages:
            selectedServicePackages ?? this.selectedServicePackages,
        requestStatus: requestStatus ?? this.requestStatus,
        moduleStatus: moduleStatus ?? this.moduleStatus,
      );

  @override
  List<Object> get props => <Object>[
        tabIndex,
        serviceTypes,
        availableServiceTypes,
        selectedServices,
        selectedServicePackages,
        requestStatus,
        moduleStatus,
      ];
}
