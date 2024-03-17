import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:salon_template/global.dart';

part 'services_management_state.dart';

class ServicesManagementCubit extends Cubit<ServicesManagementState> {
  final AppServices _appServices;
  final ServicesRepository _servicesRepository;
  final AppSettingsCache _appSettingsCache;

  ServicesManagementCubit({
    required AppServices appServices,
    required ServicesRepository servicesRepository,
    required AppSettingsCache appSettingsCache,
    required List<String> serviceTypes,
    required List<String> availableServiceTypes,
    required List<Service> selectedServices,
    required List<ServicesPackage> selectedServicePackages,
  })  : _appServices = appServices,
        _appSettingsCache = appSettingsCache,
        _servicesRepository = servicesRepository,
        super(
          ServicesManagementState(
            selectedServices: selectedServices,
            selectedServicePackages: selectedServicePackages,
          ),
        );

  Future<void> init() async {
    await getAllServices();
  }

  Future<void> getAllServices() async {
    emit(state.copyWith(moduleStatus: RequestStatus.loading));

    try {
      List<Service> services = <Service>[];
      List<ServicesPackage> servicesPackages = <ServicesPackage>[];
      List<ServicesPackage> tempServicesPackages = <ServicesPackage>[];

      // Get all services and service packages
      await Future.wait(<Future<List<Object>?>>[
        _servicesRepository.getAllServices().then(
              (Either<ApiException, List<Service>> value) => value.fold(
                (ApiException l) => null,
                (List<Service> r) => services = r,
              ),
            ),
        _servicesRepository.getAllServicesPackages().then(
              (Either<ApiException, List<ServicesPackage>> value) => value.fold(
                (ApiException l) => null,
                (List<ServicesPackage> r) => tempServicesPackages = r,
              ),
            ),
      ]);

      // Add services to each package.
      for (ServicesPackage package in tempServicesPackages) {
        package = package.copyWith(
          services: services.getByIds(package.servicesIds),
        );
        servicesPackages.add(package);
      }

      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
          selectedServices: services,
          selectedServicePackages: servicesPackages,
        ),
      );
    } catch (e) {
      logger.e('Error getting services: $e');
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  void setServiceStatus(Service service, bool isActive) {
    final Service newService = service.copyWith(isActive: isActive);

    // Update the state
    updateService(newService);

    _servicesRepository
        .updateService(
          serviceId: service.id,
          isActive: isActive,
        )
        .then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              // Revert the change
              updateService(service);
            },
            (r) => null,
          ),
        );
  }

  void setServicePackageStatus(ServicesPackage servicePackage, bool isActive) {
    final ServicesPackage newServicePackage =
        servicePackage.copyWith(isActive: isActive);

    // Update the state
    updateServicePackage(newServicePackage);

    _servicesRepository
        .updateServicesPackage(
          servicesPackageId: servicePackage.id,
          isActive: isActive,
        )
        .then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              // Revert the change
              updateServicePackage(servicePackage);
            },
            (r) => null,
          ),
        );
  }

  Future<void> onReorderServices(int oldIndex, int newIndex) async {
    final int index = newIndex < oldIndex ? newIndex : newIndex - 1;

    final List<Service> newSelectedServices = state.selectedServices.toList();

    final Service service = newSelectedServices.removeAt(oldIndex);
    newSelectedServices.insert(index, service);

    final UserPreferences newAppSettings = _appServices.userPreferences
        .copyWith(serviceOrder: newSelectedServices.getOrderMap());

    emit(state.copyWith(selectedServices: newSelectedServices));

    // Update current app settings
    _appServices.userPreferences = newAppSettings;

    // Save new setting to cache
    await _appSettingsCache.putUserPreferences(newAppSettings);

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

    final UserPreferences newAppSettings =
        _appServices.userPreferences.copyWith(
      servicePackageOrder: newSelectedServicePackages.getOrderMap(),
    );

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));

    // Update current app settings
    _appServices.userPreferences = newAppSettings;

    // Save new setting to cache
    await _appSettingsCache.putUserPreferences(newAppSettings);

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
    final int servicePackageIndex = state.selectedServicePackages.indexWhere(
      (ServicesPackage element) => element.id == servicePackage.id,
    );
    final List<ServicesPackage> newSelectedServicePackages =
        state.selectedServicePackages.toList();
    newSelectedServicePackages
      ..removeAt(servicePackageIndex)
      ..insert(servicePackageIndex, servicePackage);

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }
}
