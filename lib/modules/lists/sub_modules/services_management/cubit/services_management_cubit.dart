import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'services_management_state.dart';

class ServicesManagementCubit extends Cubit<ServicesManagementState> {
  final UserSettingsCubit _userSettingsCubit;
  final ServicesRepository _servicesRepository;
  final AppSettingsCache _appSettingsCache;

  ServicesManagementCubit({
    required UserSettingsCubit userSettingsCubit,
    required ServicesRepository servicesRepository,
    required AppSettingsCache appSettingsCache,
  }) : _userSettingsCubit = userSettingsCubit,
       _appSettingsCache = appSettingsCache,
       _servicesRepository = servicesRepository,
       super(const ServicesManagementState());

  Future<void> init(UserPreferences userPreferences) async {
    emit(state.copyWith(commonServices: AppStrings.servicesTypes));
    await getAllServices(userPreferences);
  }

  Future<void> getAllServices(UserPreferences userPreferences) async {
    emit(state.copyWith(moduleStatus: RequestStatus.loading));

    try {
      List<Service> services = <Service>[];
      List<ServicesPackage> servicesPackages = <ServicesPackage>[];

      // Get all services and service packages
      await Future.wait(<Future<List<Object>?>>[
        _servicesRepository
            .getAllServices(userPreferences: userPreferences)
            .then(
              (Either<ApiException, List<Service>> value) => value.fold(
                (ApiException l) => null,
                (List<Service> r) => services = r,
              ),
            ),
        _servicesRepository
            .getAllServicesPackages(userPreferences: userPreferences)
            .then(
              (Either<ApiException, List<ServicesPackage>> value) => value.fold(
                (ApiException l) => null,
                (List<ServicesPackage> r) => servicesPackages = r,
              ),
            ),
      ]);

      if (!isClosed) {
        emit(
          state.copyWith(
            moduleStatus: RequestStatus.success,
            selectedServices: services,
            selectedServicePackages: servicesPackages,
            isNewSalon: services.isEmpty,
          ),
        );
      }
    } catch (e) {
      logger.e('Error getting services: $e');
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  void setServiceStatus(Service service, bool isActive) {
    final Service newService = service.copyWith(isActive: isActive);

    // Mark this service as loading
    _setServiceRequestStatus(service.id, RequestStatus.loading);

    _servicesRepository
        .updateService(serviceId: service.id, isActive: isActive)
        .then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              // Revert the change
              updateService(service);
              _setServiceRequestStatus(service.id, RequestStatus.failure);
            },
            (r) {
              updateService(newService);
              _setServiceRequestStatus(service.id, RequestStatus.success);
            },
          ),
        );
  }

  void setServicePackageStatus(ServicesPackage servicePackage, bool isActive) {
    final ServicesPackage newServicePackage = servicePackage.copyWith(
      isActive: isActive,
    );

    // Mark this package as loading
    _setPackageRequestStatus(servicePackage.id, RequestStatus.loading);

    // Update the state optimistically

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
              _setPackageRequestStatus(
                servicePackage.id,
                RequestStatus.failure,
              );
            },
            (r) {
              updateServicePackage(newServicePackage);
              _setPackageRequestStatus(
                servicePackage.id,
                RequestStatus.success,
              );
            },
          ),
        );
  }

  void _setServiceRequestStatus(String id, RequestStatus status) {
    final Map<String, RequestStatus> updated = Map<String, RequestStatus>.from(
      state.serviceRequestStatus,
    );
    if (id.isEmpty) {
      return;
    }
    updated[id] = status;
    emit(state.copyWith(serviceRequestStatus: updated));
  }

  void _setPackageRequestStatus(String id, RequestStatus status) {
    final Map<String, RequestStatus> updated = Map<String, RequestStatus>.from(
      state.packageRequestStatus,
    );
    if (id.isEmpty) {
      return;
    }
    updated[id] = status;
    emit(state.copyWith(packageRequestStatus: updated));
  }

  Future<void> onReorderServices(int oldIndex, int newIndex) async {
    try {
      final int index = newIndex < oldIndex ? newIndex : newIndex - 1;

      final List<Service> newSelectedServices = state.selectedServices.toList();

      final Service service = newSelectedServices.removeAt(oldIndex);
      newSelectedServices.insert(index, service);

      final UserPreferences newAppSettings = _userSettingsCubit
          .state
          .userPreferences
          .copyWith(serviceOrder: newSelectedServices.getOrderMap());

      emit(state.copyWith(selectedServices: newSelectedServices));

      // Update current app settings
      _userSettingsCubit.updateUserPreferences(newAppSettings);

      // Save new setting to cache
      await _appSettingsCache.putUserPreferences(newAppSettings);
    } catch (e) {
      logger.e('Error reordering services: $e');
    }
  }

  Future<void> onReorderServicesPackages(int oldIndex, int newIndex) async {
    try {
      final int index = newIndex < oldIndex ? newIndex : newIndex - 1;

      final List<ServicesPackage> newSelectedServicePackages = state
          .selectedServicePackages
          .toList();

      final ServicesPackage servicePackage = newSelectedServicePackages
          .removeAt(oldIndex);
      newSelectedServicePackages.insert(index, servicePackage);

      final UserPreferences newAppSettings = _userSettingsCubit
          .state
          .userPreferences
          .copyWith(
            servicePackageOrder: newSelectedServicePackages.getOrderMap(),
          );

      emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));

      // Update current app settings
      _userSettingsCubit.updateUserPreferences(newAppSettings);

      // Save new setting to cache
      await _appSettingsCache.putUserPreferences(newAppSettings);
    } catch (e) {
      logger.e('Error reordering service packages: $e');
    }
  }

  void addNewService(Service service, {String? serviceKey}) {
    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices.add(service);

    // If serviceKey is provided, remove it from commonServices
    if (serviceKey != null && state.commonServices.contains(serviceKey)) {
      final List<String> updatedCommonServices = state.commonServices
          .where((String key) => key != serviceKey)
          .toList();
      emit(state.copyWith(commonServices: updatedCommonServices));
    }

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  Future<Either<String, Service>> createService(
    Service service, {
    String? serviceKey,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    return _servicesRepository
        .createService(service: service)
        .then(
          (Either<ApiException, Service> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Service>(l.message);
            },
            (Service r) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              // Add the new service to selectedServices
              addNewService(r, serviceKey: serviceKey);
              return Right<String, Service>(r);
            },
          ),
        );
  }

  void addNewServicePackage(ServicesPackage servicePackage) {
    final List<ServicesPackage> newSelectedServicePackages = state
        .selectedServicePackages
        .toList();
    newSelectedServicePackages.add(servicePackage);

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }

  void updateService(Service service) {
    final int serviceIndex = state.selectedServices.indexWhere(
      (Service element) => element.id == service.id,
    );

    if (serviceIndex == -1) {
      return;
    }

    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices[serviceIndex] = service;

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  void updateServicePackage(ServicesPackage servicePackage) {
    final int servicePackageIndex = state.selectedServicePackages.indexWhere(
      (ServicesPackage element) => element.id == servicePackage.id,
    );

    if (servicePackageIndex == -1) {
      return;
    }

    final List<ServicesPackage> newSelectedServicePackages = state
        .selectedServicePackages
        .toList();
    newSelectedServicePackages[servicePackageIndex] = servicePackage;

    emit(state.copyWith(selectedServicePackages: newSelectedServicePackages));
  }

  Future<bool> refreshPackages() async {
    try {
      final UserPreferences userPreferences =
          _userSettingsCubit.state.userPreferences;
      await _getPackages(userPreferences);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _getPackages(UserPreferences userPreferences) async {
    List<ServicesPackage> servicesPackages = <ServicesPackage>[];

    await _servicesRepository
        .getAllServicesPackages(userPreferences: userPreferences)
        .then(
          (Either<ApiException, List<ServicesPackage>> value) => value.fold(
            (ApiException l) => throw l,
            (List<ServicesPackage> r) => servicesPackages = r,
          ),
        );

    if (!isClosed) {
      emit(state.copyWith(selectedServicePackages: servicesPackages));
    }
  }

  void updateServiceInPackages(Service service) {
    updateService(service);

    _updatePackagesLocally(service);
  }

  void _updatePackagesLocally(Service updatedService) {
    final List<ServicesPackage> updatedPackages = state.selectedServicePackages
        .map((ServicesPackage package) {
          final int serviceIndex = package.services.indexWhere(
            (Service service) => service.id == updatedService.id,
          );

          if (serviceIndex != -1) {
            final List<Service> updatedServices = List<Service>.from(
              package.services,
            );
            updatedServices[serviceIndex] = updatedService;

            return package.setNewServices(updatedServices);
          }
          return package;
        })
        .toList();

    emit(state.copyWith(selectedServicePackages: updatedPackages));
  }

  @override
  Future<void> close() {
    if (GetIt.I.isRegistered<ServicesManagementCubit>()) {
      GetIt.I.unregister<ServicesManagementCubit>();
    }
    return super.close();
  }
}
