import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/extensions/list_extension.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'services_package_editing_state.dart';

class ServicesPackageEditingCubit extends Cubit<ServicesPackageEditingState> {
  final ServicesRepository _servicesRepository;

  ServicesPackageEditingCubit(
    this._servicesRepository, {
    String? name,
    String? description,
    Duration? duration,
    List<Service>? services,
    double? price,
    bool isActive = true,
    ServicesPackage? originalPackage,
  }) : super(
         ServicesPackageEditingState(
           name: name,
           description: description,
           duration: duration,
           services: services,
           price: price,
           isActive: isActive,
           originalPackage: originalPackage,
         ),
       );

  void setName(String name) => emit(state.copyWith(name: name));

  void setDescription(String description) {
    final String safe = description.length > 255 ? description.substring(0, 255) : description;
    emit(state.copyWith(description: safe));
  }

  void setDuration(Duration duration) =>
      emit(state.copyWith(duration: duration));

  void setImage(MultipartFile? image) => emit(state.copyWith(image: image));

  void setServices(List<Service>? services) =>
      emit(state.copyWith(services: services));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  Future<Either<String, ServicesPackage>> createNewPackage() async {
    // Validate the form.
    if (state.services == null || state.services!.isEmpty) {
      return Left<String, ServicesPackage>(
        LocaleKeys.you_should_select_service.tr(),
      );
    }

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      ServicesPackage servicesPackage = ServicesPackage(
        id: 'id',
        name: state.name ?? '',
        description: state.description?.trim(),
        duration: state.duration ?? const Duration(minutes: 30),
        price: state.price ?? 0,
        services: state.services!,
        orderCount: 0,
      );
      return await _servicesRepository
          .createServicePackage(
            servicePackage: servicesPackage,
            image: state.image,
          )
          .then(
            (Either<ApiException, ServicesPackage> value) => value.fold(
              (ApiException l) => Left<String, ServicesPackage>(l.message),
              (ServicesPackage r) {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.packages,
                  StaleKey.home,
                  StaleKey.reservationManagement,
                ]);
                return Right<String, ServicesPackage>(r);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      logger.e('Error while creating new package: $e');
      return Left<String, ServicesPackage>(LocaleKeys.error_happened.tr());
    }
  }

  Future<Either<String, ServicesPackage>> updatePackage({
    required ServicesPackage servicesPackage,
  }) async {
    // Validate the form.
    if (state.services == null || state.services!.isEmpty) {
      return Left<String, ServicesPackage>(
        LocaleKeys.you_should_select_service.tr(),
      );
    }

    List<String>? newServicesIds;
    // Set newServicesIds based on the original package
    // If there is no changes between the original package services and the current services,
    // we can use the original package services ids to avoid unnecessary updates.
    //
    if (state.originalPackage != null &&
        state.originalPackage!.services.isNotEmpty &&
        !state.originalPackage!.services.deepEquals(
          state.services ?? <Service>[],
        )) {
      newServicesIds = state.services!
          .map((Service service) => service.id)
          .toList();
    }

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      return await _servicesRepository
          .updateServicesPackage(
            servicesPackageId: servicesPackage.id,
            name: servicesPackage.name,
            description: servicesPackage.description,
            duration: servicesPackage.duration,
            price: servicesPackage.price,
            isActive: servicesPackage.isActive,
            image: state.image,
            newServicesIds: newServicesIds,
          )
          .then(
            (Either<ApiException, ServicesPackage> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, ServicesPackage>(l.message);
              },
              (ServicesPackage r) {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.packages,
                  StaleKey.home,
                  StaleKey.reservationManagement,
                ]);

                return Right<String, ServicesPackage>(
                  r.copyWith(
                    orderCount: servicesPackage.orderCount,
                    order: servicesPackage.order,
                    services: state.services,
                  ),
                );
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      logger.e('Error while updating package: $e');
      return Left<String, ServicesPackage>(LocaleKeys.error_happened.tr());
    }
  }

  /// Delete services package and return list of affected items.
  /// Returns empty list as packages don't have dependents (for future support).
  Future<Either<String, List<String>>> deletePackage({
    required ServicesPackage servicesPackage,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    return _servicesRepository.deletePackage(servicesPackage.id).then(
      (Either<ApiException, List<String>> value) => value.fold(
        (ApiException l) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
          return Left<String, List<String>>(l.message);
        },
        (List<String> affectedItems) {
          emit(state.copyWith(requestStatus: RequestStatus.success));
          GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
            StaleKey.packages,
            StaleKey.home,
            StaleKey.reservationManagement,
          ]);
          return Right<String, List<String>>(affectedItems);
        },
      ),
    );
  }
}
