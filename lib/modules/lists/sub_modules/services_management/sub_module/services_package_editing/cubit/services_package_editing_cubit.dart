import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'services_package_editing_state.dart';

class ServicesPackageEditingCubit extends Cubit<ServicesPackageEditingState> {
  final ServicesRepository _servicesRepository;

  ServicesPackageEditingCubit(
    this._servicesRepository, {
    String? name,
    List<Service>? services,
    double? price,
    bool isActive = true,
  }) : super(
          ServicesPackageEditingState(
            name: name,
            services: services,
            price: price,
            isActive: isActive,
          ),
        );

  void setName(String name) => emit(state.copyWith(name: name));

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
                return Right<String, ServicesPackage>(r);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      logger.e('Error while creating new package: $e');
      return Left<String, ServicesPackage>(LocaleKeys.error_happend.tr());
    }
  }

  Future<Either<String, ServicesPackage>> updatePackage({
    required ServicesPackage servicesPackage,
    List<String>? newServicesIds,
    List<String>? removedServicesIds,
  }) async {
    // Validate the form.
    if (state.services == null || state.services!.isEmpty) {
      return Left<String, ServicesPackage>(
        LocaleKeys.you_should_select_service.tr(),
      );
    }

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      return await _servicesRepository
          .updateServicesPackage(
            servicesPackageId: servicesPackage.id,
            name: servicesPackage.name,
            price: servicesPackage.price,
            isActive: servicesPackage.isActive,
            image: state.image,
            newServicesIds: newServicesIds,
            removedServicesIds: removedServicesIds,
          )
          .then(
            (Either<ApiException, ServicesPackage> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, ServicesPackage>(l.message);
              },
              (void r) {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                return Right<String, ServicesPackage>(servicesPackage);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      logger.e('Error while updating package: $e');
      return Left<String, ServicesPackage>(LocaleKeys.error_happend.tr());
    }
  }
}
