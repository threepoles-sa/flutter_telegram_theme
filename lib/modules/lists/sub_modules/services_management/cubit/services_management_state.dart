part of 'services_management_cubit.dart';

class ServicesManagementState extends Equatable {
  final int tabIndex;

  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicePackages;

  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;

  const ServicesManagementState({
    this.selectedServices = const <Service>[],
    this.selectedServicePackages = const <ServicesPackage>[],
    this.requestStatus = RequestStatus.initial,
    this.moduleStatus = RequestStatus.initial,
    this.tabIndex = 0,
  });

  ServicesManagementState copyWith({
    int? tabIndex,
    List<String>? serviceTypes,
    List<String>? availableServiceTypes,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicePackages,
    RequestStatus? requestStatus,
    RequestStatus? moduleStatus,
  }) =>
      ServicesManagementState(
        tabIndex: tabIndex ?? this.tabIndex,
        selectedServices: selectedServices ?? this.selectedServices,
        selectedServicePackages:
            selectedServicePackages ?? this.selectedServicePackages,
        requestStatus: requestStatus ?? this.requestStatus,
        moduleStatus: moduleStatus ?? this.moduleStatus,
      );

  @override
  List<Object> get props => <Object>[
        tabIndex,
        selectedServices,
        selectedServicePackages,
        requestStatus,
        moduleStatus,
      ];
}
