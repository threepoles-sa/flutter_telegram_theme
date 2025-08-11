part of 'services_management_cubit.dart';

class ServicesManagementState extends Equatable {
  final int tabIndex;

  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicePackages;
  final bool isNewSalon;
  final List<String> commonServices;

  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;

  const ServicesManagementState({
    this.selectedServices = const <Service>[],
    this.selectedServicePackages = const <ServicesPackage>[],
    this.requestStatus = RequestStatus.initial,
    this.moduleStatus = RequestStatus.initial,
    this.isNewSalon = false,
    this.tabIndex = 0,
    this.commonServices = const <String>[],
  });

  ServicesManagementState copyWith({
    int? tabIndex,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicePackages,
    bool? isNewSalon,
    RequestStatus? requestStatus,
    RequestStatus? moduleStatus,
    List<String>? commonServices,
  }) =>
      ServicesManagementState(
        tabIndex: tabIndex ?? this.tabIndex,
        selectedServices: selectedServices ?? this.selectedServices,
        selectedServicePackages:
            selectedServicePackages ?? this.selectedServicePackages,
        requestStatus: requestStatus ?? this.requestStatus,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        isNewSalon: isNewSalon ?? this.isNewSalon,
        commonServices: commonServices ?? this.commonServices,
      );

  @override
  List<Object> get props => <Object>[
        tabIndex,
        isNewSalon,
        selectedServices,
        selectedServicePackages,
        requestStatus,
        moduleStatus,
        commonServices,
      ];
}
