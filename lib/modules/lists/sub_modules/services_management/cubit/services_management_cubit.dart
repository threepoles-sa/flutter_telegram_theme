import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/services_repository.dart';

part 'services_management_state.dart';

class ServicesManagementCubit extends Cubit<ServicesManagementState> {
  final AppServices appServices;
  final ServicesRepository servicesRepository;
  final AppSettingsCache appSettingsCache;

  ServicesManagementCubit({
    required this.appServices,
    required this.servicesRepository,
    required this.appSettingsCache,
    required List<String> serviceTypes,
    required List<String> availableServiceTypes,
    required List<Service> selectedServices,
    required List<ServicesPackage> selectedServicePackages,
  }) : super(
          ServicesManagementState(
            serviceTypes: serviceTypes,
            availableServiceTypes: availableServiceTypes,
            selectedServices: selectedServices,
            selectedServicePackages: selectedServicePackages,
          ),
        );

  Future<void> init() async {
    await getAllServices();

    // Create services types list after fetching the services from the server.
    final List<String> allServicesTypes = state.selectedServices
        .mapIndexed(
          (int index, Service service) => service.name,
        )
        .toList();

    // Add local service types to the list, if not already added.
    for (final String serviceTypeKey in AppStrings.servicesTypes) {
      final String serviceType = serviceTypeKey;

      if (!allServicesTypes.contains(serviceType)) {
        allServicesTypes.add(serviceType);
      }
    }

    // Add service types that not selected yet to the available service types list.
    final List<String> availableServiceTypes = <String>[];
    for (final String serviceType in allServicesTypes) {
      if (!state.serviceTypes.contains(serviceType)) {
        availableServiceTypes.add(serviceType);
      }
    }

    emit(state.copyWith(serviceTypes: allServicesTypes));
  }

  Future<void> getAllServices() async {
    emit(state.copyWith(moduleStatus: RequestStatus.loading));

    try {
      List<Service> services = <Service>[];
      List<ServicesPackage> servicesPackages = <ServicesPackage>[];

      await servicesRepository.getAllServices().then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException l) => null,
              (List<Service> r) => services = r,
            ),
          );
      await servicesRepository.getAllServicesPackages().then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException l) => null,
              (List<ServicesPackage> r) => servicesPackages = r,
            ),
          );

      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
          selectedServices: services,
          selectedServicePackages: servicesPackages,
        ),
      );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  void setServiceStatus(Service service, bool isActive) {
    final Service newService = service.copyWith(isActive: isActive);
    final int serviceIndex = state.selectedServices.indexOf(service);
    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices
      ..removeAt(serviceIndex)
      ..insert(serviceIndex, newService);

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  void setServicePackageStatus(ServicesPackage servicePackage, bool isActive) {
    final ServicesPackage newServicePackage =
        servicePackage.copyWith(isActive: isActive);
    final int servicePackageIndex =
        state.selectedServicePackages.indexOf(servicePackage);
    final List<ServicesPackage> newSelectedServicePackages =
        state.selectedServicePackages.toList();
    newSelectedServicePackages
      ..removeAt(servicePackageIndex)
      ..insert(servicePackageIndex, newServicePackage);

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }

  Future<void> onReorderServices(int oldIndex, int newIndex) async {
    final int index = newIndex < oldIndex ? newIndex : newIndex - 1;

    final List<Service> newSelectedServices = state.selectedServices.toList();

    final Service service = newSelectedServices.removeAt(oldIndex);
    newSelectedServices.insert(index, service);

    final UserPreferences newAppSettings = appServices.userPreferences
        .copyWith(serviceOrder: newSelectedServices.getOrderMap());

    emit(state.copyWith(selectedServices: newSelectedServices));

    // Update current app settings
    appServices.userPreferences = newAppSettings;

    // Save new setting to cache
    await appSettingsCache.putUserPreferences(newAppSettings);

    // Save new arrangement in the Firestore if the user is the owner
    // if (!isUserSpecialist) {
    //   saveServicesOrderInFirestore();
    // }
  }

  Future<void> onReorderServicesPackages(int oldIndex, int newIndex) async {
    final int index = newIndex < oldIndex ? newIndex : newIndex - 1;

    final List<ServicesPackage> newSelectedServicePackages =
        state.selectedServicePackages.toList();

    final ServicesPackage servicePackage =
        newSelectedServicePackages.removeAt(oldIndex);
    newSelectedServicePackages.insert(index, servicePackage);

    final UserPreferences newAppSettings = appServices.userPreferences.copyWith(
      servicePackageOrder: newSelectedServicePackages.getOrderMap(),
    );

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));

    // Update current app settings
    appServices.userPreferences = newAppSettings;

    // Save new setting to cache
    await appSettingsCache.putUserPreferences(newAppSettings);

    // Save new arrangement in the Firestore if the user is the owner
    // if (!isUserSpecialist) {
    //   saveServicesGroupsOrderInFirestore();
    // }
  }

  void addNewService(Service service) {
    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices.add(service);

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  void addNewServicePackage(ServicesPackage servicePackage) {
    final List<ServicesPackage> newSelectedServicePackages =
        state.selectedServicePackages.toList();
    newSelectedServicePackages.add(servicePackage);

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }

  void updateService(Service service) {
    final int serviceIndex = state.selectedServices
        .indexWhere((Service element) => element.id == service.id);
    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices
      ..removeAt(serviceIndex)
      ..insert(serviceIndex, service);

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  void updateServicePackage(ServicesPackage servicePackage) {
    final int servicePackageIndex = state.selectedServicePackages
        .indexWhere((ServicesPackage element) => element.id == servicePackage.id);
    final List<ServicesPackage> newSelectedServicePackages =
        state.selectedServicePackages.toList();
    newSelectedServicePackages
      ..removeAt(servicePackageIndex)
      ..insert(servicePackageIndex, servicePackage);

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }
}
