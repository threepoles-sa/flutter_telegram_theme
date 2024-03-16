import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'services_package_editing_state.dart';

class ServicesPackageEditingCubit extends Cubit<ServicesPackageEditingState> {
  final ServicesRepository _servicesRepository;

  ServicesPackageEditingCubit(
    this._servicesRepository, {
    String? name,
    Object? image,
    List<Service>? services,
    double? price,
    bool isActive = true,
  }) : super(
          ServicesPackageEditingState(
            name: name,
            image: image,
            services: services,
            price: price,
            isActive: isActive,
          ),
        );

  void setName(String name) => emit(state.copyWith(name: name));

  void setImage(Object? image) => emit(state.copyWith(image: image));

  void setServices(List<Service>? services) =>
      emit(state.copyWith(services: services));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  Future<ServicesPackage?> createNewPackage({
    required BuildContext context,
  }) async {
    // Validate the form.
    if (state.services == null || state.services!.isEmpty) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.you_should_select_service.tr(),
      );
      return null;
    }

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      ServicesPackage servicesPackage = ServicesPackage(
        id: 'id',
        name: state.name ?? '',
        price: state.price ?? 0,
        services: state.services!,
        servicesIds: state.services!.getIds,
        orderCount: 0,
      );
      return await _servicesRepository
          .createServicePackage(servicesPackage)
          .then(
            (Either<ApiException, String> value) => value.fold(
              (ApiException l) => null,
              (String r) {
                emit(state.copyWith(requestStatus: RequestStatus.success));

                return servicesPackage.copyWith(
                  id: r,
                );
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
    return null;
  }

  Future<ServicesPackage?> updatePackage({
    required BuildContext context,
    required ServicesPackage servicesPackage,
    List<String>? newServicesIds,
    List<String>? removedServicesIds,
  }) async {
    // Validate the form.
    if (state.services == null || state.services!.isEmpty) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.you_should_select_service.tr(),
      );
      return null;
    }

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      return await _servicesRepository
          .updateServicesPackage(
            servicesPackageId: servicesPackage.id,
            name: servicesPackage.name,
            price: servicesPackage.price,
            isActive: servicesPackage.isActive,
            newServicesIds: newServicesIds,
            removedServicesIds: removedServicesIds,
          )
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) {
                CustomSnackBar.error(
                  context,
                  message: l.message,
                );
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return null;
              },
              (void r) {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                return servicesPackage;
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
    return null;
  }
}
