import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'service_editing_state.dart';

class ServiceEditingCubit extends Cubit<ServiceEditingState> {
  ServiceEditingCubit({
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

  void setServiceType(ServiceType serviceType) =>
      emit(state.copyWith(serviceType: serviceType));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  void submit({
    required BuildContext context,
  }) {
    // Validate the form.
    if (state.serviceType == null) {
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
  }
}
