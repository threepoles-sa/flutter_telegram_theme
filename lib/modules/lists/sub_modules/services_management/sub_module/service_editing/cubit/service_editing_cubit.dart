import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'service_editing_state.dart';

class ServiceEditingCubit extends Cubit<ServiceEditingState> {
  final ServicesRepository _servicesRepository;

  ServiceEditingCubit(
    this._servicesRepository, {
    required bool isActive,
    MultipartFile? image,
    String? serviceType,
    String? description,
    Duration? duration,
    double? price,
    Service? originalService,
  }) : super(
         ServiceEditingState(
           image: image,
           price: price,
           duration: duration,
           isActive: isActive,
           name: serviceType,
           description: description,
           originalService: originalService,
         ),
       );

  void setImage(MultipartFile? image) => emit(state.copyWith(image: image));

  void setServiceName(String name) => emit(state.copyWith(name: name));

  void setDescription(String description) {
    final String safe = description.length > 255
        ? description.substring(0, 255)
        : description;
    emit(state.copyWith(description: safe));
  }

  void setDuration(Duration duration) =>
      emit(state.copyWith(duration: duration));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  void setSelectedPlaceholderKey(String? key) =>
      emit(state.copyWith(selectedPlaceholderKey: key));

  void resetState() {
    emit(
      const ServiceEditingState(
        image: null,
        price: null,
        duration: Duration(minutes: 30),
        isActive: true,
        name: '',
        description: '',
        originalService: null,
      ),
    );
  }

  Future<Either<String, Service>> createService() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    Service newService = Service(
      id: 'id',
      name: state.name ?? '',
      description: state.description?.trim(),
      duration: state.duration ?? const Duration(minutes: 30),
      price: state.price ?? 0,
      orderCount: 0,
      isActive: state.isActive,
    );

    return _servicesRepository
        .createService(service: newService, image: state.image)
        .then(
          (Either<ApiException, Service> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Service>(l.message);
            },
            (Service r) async {
              // Update local data
              final AppServices? appServices =
                  GetIt.I.isRegistered<AppServices>()
                  ? GetIt.I<AppServices>()
                  : null;

              if (appServices != null &&
                  appServices.isAbleToCompleteSetupProcess &&
                  !(appServices.salon?.hasServices ?? false)) {
                GetIt.I<AppServices>()
                  ..updateSalon(
                    GetIt.I<AppServices>().salon!.copyWith(
                      services: <String>[
                        ...appServices.salon?.services ?? <String>[],
                        r.id,
                      ],
                    ),
                  )
                  ..updateSetupProgress(isServicesCompleted: true);
              }

              emit(state.copyWith(requestStatus: RequestStatus.success));
              GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                StaleKey.services,
                StaleKey.home,
                StaleKey.reservationManagement,
              ]);
              return Right<String, Service>(r);
            },
          ),
        );
  }

  Future<Either<String, Service>> updateService({
    required Service service,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final Service newService = service.copyWith(
      name: state.name ?? '',
      description: state.description?.trim(),
      duration: state.duration,
      price: state.price ?? 0,
      isActive: state.isActive,
    );

    return _servicesRepository
        .updateService(
          serviceId: service.id,
          name: newService.name,
          description: newService.description,
          duration: newService.duration,
          price: newService.price,
          isActive: newService.isActive,
          image: state.image,
        )
        .then(
          (Either<ApiException, Service> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Service>(l.message);
            },
            (Service r) async {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                StaleKey.services,
                StaleKey.home,
                StaleKey.reservationManagement,
              ]);
              return Right<String, Service>(r);
            },
          ),
        );
  }

  /// Delete service and return list of affected packages.
  /// Returns backend message and package names if any, empty list if none.
  Future<Either<String, DeleteServiceResult>> deleteService({
    required Service service,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    return _servicesRepository
        .deleteService(int.parse(service.id))
        .then(
          (Either<ApiException, DeleteServiceResult> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, DeleteServiceResult>(l.message);
            },
            (DeleteServiceResult result) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                StaleKey.services,
                StaleKey.packages,
                StaleKey.home,
                StaleKey.reservationManagement,
              ]);
              return Right<String, DeleteServiceResult>(result);
            },
          ),
        );
  }
}
