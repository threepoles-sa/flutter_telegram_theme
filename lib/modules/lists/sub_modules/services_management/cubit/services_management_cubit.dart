import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/repositories/services_repository.dart';

part 'services_management_state.dart';

class ServicesManagementCubit extends Cubit<ServicesManagementState> {
  final AppServices appServices;
  final ServicesRepository servicesRepository;



  ServicesManagementCubit({
    required this.appServices,
    required this.servicesRepository,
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

  // Future<void> onReorderServices(int oldIndex, int newIndex) async {
  //   if (oldIndex < newIndex) {
  //     newIndex -= 1;
  //   }
  //
  //   final service = state.services.removeAt(oldIndex);
  //   state.services.insert(newIndex, service);
  //
  //   final newAppSettings =
  //       appSettings.copyWith(serviceOrder: state.services.getOrderMap());
  //
  //   // Update current app settings
  //   appServices.appSettings = newAppSettings;
  //
  //   // Save new setting to cache
  //   await appSettingsCache.updateAppSettings(newAppSettings);
  //
  //   // Save new arrangement in the Firestore if the user is the owner
  //   if (!isUserSpecialist) {
  //     saveServicesOrderInFirestore();
  //   }
  // }
  //
  // Future<void> onReorderServicesGroup(int oldIndex, int newIndex) async {
  //   if (oldIndex < newIndex) {
  //     newIndex -= 1;
  //   }
  //
  //   final service = servicesGroups.removeAt(oldIndex);
  //   servicesGroups.insert(newIndex, service);
  //   update();
  //
  //   final newAppSettings =
  //       appSettings.copyWith(servicePackageOrder: servicesGroups.getOrderMap());
  //
  //   // Update current app settings
  //   appServices.appSettings = newAppSettings;
  //
  //   // Save new setting to cache
  //   await appSettingsCache.updateAppSettings(newAppSettings);
  //
  //   // Save new arrangement in the Firestore if the user is the owner
  //   if (!isUserSpecialist) {
  //     saveServicesGroupsOrderInFirestore();
  //   }
  // }
}
