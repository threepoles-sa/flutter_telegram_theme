import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user_preferences.dart';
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
    required List<ServiceType> serviceTypes,
    required List<ServiceType> availableServiceTypes,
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

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  void setServiceStatus(Service service, bool isActive) {
    final Service newService = service.copyWith(enabled: isActive);
    final int serviceIndex = state.selectedServices.indexOf(service);
    final List<Service> newSelectedServices = state.selectedServices.toList();
    newSelectedServices
      ..removeAt(serviceIndex)
      ..insert(serviceIndex, newService);

    emit(state.copyWith(selectedServices: newSelectedServices));
  }

  void setServicePackageStatus(ServicesPackage servicePackage, bool isActive) {
    final ServicesPackage newServicePackage =
        servicePackage.copyWith(enabled: isActive);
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
}
