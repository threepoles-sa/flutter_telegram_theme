import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'services_package_editing_state.dart';

class ServicesPackageEditingCubit extends Cubit<ServicesPackageEditingState> {
  ServicesPackageEditingCubit({
    String? arName,
    String? enName,
    Object? image,
    List<Service>? services,
    double? price,
    bool isActive = true,
  }) : super(
          ServicesPackageEditingState(
            arName: arName,
            enName: enName,
            image: image,
            services: services,
            price: price,
            isActive: isActive,
          ),
        );

  void setArName(String arName) => emit(state.copyWith(arName: arName));

  void setEnName(String enName) => emit(state.copyWith(enName: enName));

  void setImage(Object? image) => emit(state.copyWith(image: image));

  void setServices(List<Service>? services) =>
      emit(state.copyWith(services: services));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));

  void submit({required BuildContext context}) {
    // Validate the form.
    if ((state.arName == null || state.arName!.isEmpty) &&
        (state.enName == null || state.enName!.isEmpty)) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.please_enter_package_name_in_ar_or_en.tr(),
      );
      return;
    }

    if (state.services == null || state.services!.isEmpty) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.you_should_select_service.tr(),
      );
      return;
    }

    if (state.price == null || state.price! <= 0) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.enter_total_group_services_price.tr(),
      );
      return;
    }

    // TODO: Implement submitting the form.
  }
}
