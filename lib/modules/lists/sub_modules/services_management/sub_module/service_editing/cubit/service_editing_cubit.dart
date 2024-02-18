import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';

part 'service_editing_state.dart';

class ServiceEditingCubit extends Cubit<ServiceEditingState> {
  final ServicesRepository _servicesRepository;

  ServiceEditingCubit(
    this._servicesRepository, {
    required bool isActive,
    Object? image,
    ServiceType? serviceType,
    double? price,
  }) : super(
          ServiceEditingState(
            image: image,
            price: price,
            isActive: isActive,
            serviceType: serviceType,
          ),
        );

  void setImage(Object? image) => emit(state.copyWith(image: image));

  void setServiceType(ServiceType serviceType) => emit(
        state.copyWith(serviceType: serviceType, clearCustomServiceType: true),
      );

  void setCustomServiceType({
    String? arName,
    String? enName,
  }) =>
      emit(
        state.copyWith(
          customServiceType: ServiceType(
            arName: arName,
            enName: enName,
          ),
          clearServiceType: true,
        ),
      );

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  void submit({
    required BuildContext context,
  }) {
    // Validate the form.
    if (state.serviceType == null || state.customServiceType == null) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.you_should_select_service.tr(),
      );
      return;
    }

    if (state.price == null) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.please_enter_the_service_price.tr(),
      );
      return;
    }

    // TODO: Implement the submit function.
    _servicesRepository
        .createService(
          state.serviceType != null
              ? Service(
                  serviceTypeId: 'serviceTypeId',
                  id: 'id',
                  nameEn: state.serviceType?.enName ?? '',
                  nameAr: state.serviceType?.arName ?? '',
                  price: state.price ?? 0.0,
                  orderCount: 0,
                )
              : Service(
                  serviceTypeId: 'serviceTypeId',
                  id: 'id',
                  nameEn: state.customServiceType?.enName ?? '',
                  nameAr: state.customServiceType?.arName ?? '',
                  price: state.price ?? 0.0,
                  orderCount: 0,
                ),
        )
        .then(
          (Either<ApiException, int> value) => value.fold((ApiException l) {
            CustomSnackBar.error(
              context,
              message: l.message,
            );
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          }, (int r) async {
            if (GetIt.I.isRegistered<SetupSalonHelper>()) {
              GetIt.I<SetupSalonHelper>().updateServicesSetupStatus(false);

              // Update locla data
              await GetIt.I<AppServices>().updateServicesSetupStatus(
                isServicesCompleted: true,
                permanently: true,
              );
            }

            CustomSnackBar.successful(
              context,
              message: LocaleKeys.successfully_confirmed.tr(),
            ); // Update setup data
            emit(state.copyWith(requestStatus: RequestStatus.success));
          }),
        );
  }
}
