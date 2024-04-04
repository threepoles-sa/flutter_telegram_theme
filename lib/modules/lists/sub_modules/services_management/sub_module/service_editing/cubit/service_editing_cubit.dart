import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';

part 'service_editing_state.dart';

class ServiceEditingCubit extends Cubit<ServiceEditingState> {
  final ServicesRepository _servicesRepository;

  ServiceEditingCubit(
    this._servicesRepository, {
    required bool isActive,
    MultipartFile? image,
    String? serviceType,
    double? price,
  }) : super(
          ServiceEditingState(
            image: image,
            price: price,
            isActive: isActive,
            name: serviceType,
          ),
        );

  void setImage(MultipartFile? image) => emit(state.copyWith(image: image));

  void setServiceName(String name) => emit(state.copyWith(name: name));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  Future<Either<String, Service>> createService() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    Service newService = Service(
      id: 'id',
      name: state.name ?? '',
      price: state.price ?? 0,
      orderCount: 0,
      isActive: state.isActive,
    );

    return _servicesRepository
        .createService(service: newService, image: state.image)
        .then(
          (Either<ApiException, Service> value) => value.fold((ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            return Left<String, Service>(l.message);
          }, (Service r) async {
            if (GetIt.I.isRegistered<SetupSalonHelper>()) {
              GetIt.I<SetupSalonHelper>().updateServicesSetupStatus(false);

// Update local data
              await GetIt.I<AppServices>().updateServicesSetupStatus(
                isServicesCompleted: true,
                permanently: true,
              );
            }

            emit(state.copyWith(requestStatus: RequestStatus.success));
            return Right<String, Service>(r);
          }),
        );
  }

  Future<Either<String, Service>> updateService({
    required Service service,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final Service newService = service.copyWith(
      name: state.name ?? '',
      price: state.price ?? 0,
      isActive: state.isActive,
    );

    return _servicesRepository
        .updateService(
          serviceId: service.id,
          name: newService.name,
          price: newService.price,
          isActive: newService.isActive,
          image: state.image,
        )
        .then(
          (Either<ApiException, Service> value) => value.fold((ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            return Left<String, Service>(l.message);
          }, (Service r) async {
            if (GetIt.I.isRegistered<SetupSalonHelper>()) {
              GetIt.I<SetupSalonHelper>().updateServicesSetupStatus(false);

              // Update local data
              await GetIt.I<AppServices>().updateServicesSetupStatus(
                isServicesCompleted: true,
                permanently: true,
              );
            }
            logger.i('Updated service: ${r}');

            emit(state.copyWith(requestStatus: RequestStatus.success));
            return Right<String, Service>(r);
          }),
        );
  }
}
