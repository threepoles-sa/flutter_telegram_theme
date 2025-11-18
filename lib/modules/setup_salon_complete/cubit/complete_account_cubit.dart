import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/modules/setup_salon_complete/data/complete_account_repository.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/models/password_requirement.dart';

part 'complete_account_state.dart';

class CompleteAccountCubit extends Cubit<CompleteAccountState> {
  final CompleteAccountRepository _repository;

  /// Callback to validate step 1 form (CompleteAccountStep1Screen)
  bool Function()? validateStep1;

  /// Callback to validate step 2 form (CompleteAccountStep2Screen)
  bool Function()? validateStep2;

  CompleteAccountCubit(UserRepository userRepository)
    : _repository = CompleteAccountRepository(userRepository: userRepository),
      super(const CompleteAccountState());

  void setSalonName(String? name) => emit(
    state.copyWith(
      salonName: name?.trim(),
      isSalonNameValid: _validateSalonNameInternal(name),
      status: RequestStatus.ready,
    ),
  );

  void updateCurrentFocusNode(String? node) =>
      emit(state.copyWith(currentFocusNode: node));

  void updateReferralCode(String? referralCode) => emit(
    state.copyWith(
      referralCode: referralCode?.trim(),
      isReferralCodeValid: _validateReferralCodeInternal(referralCode),
      status: RequestStatus.ready,
    ),
  );

  bool _validateReferralCodeInternal(String? value) {
    // If empty, it's valid (optional field)
    if (value == null || value.trim().isEmpty) {
      return true;
    }
    // Must be at least 10 characters
    if (value.trim().length < 10) {
      return false;
    }
    return true;
  }

  void validateSalonName(String? value) => emit(
    state.copyWith(
      salonName: value,
      isSalonNameValid: _validateSalonNameInternal(value),
    ),
  );

  bool _validateSalonNameInternal(String? value) {
    if (value == null || value.trim().isEmpty) {
      return false;
    }
    if (value.trim().length < 3) {
      return false;
    }
    return true;
  }

  void setAddress({
    required Placemark placemark,
    required PlaceGeometry place,
  }) => emit(
    state.copyWith(
      placemark: placemark,
      placeGeometry: place,
      status: RequestStatus.ready,
    ),
  );

  void setLogo(PlatformFile? logo) =>
      emit(state.copyWith(logo: logo, status: RequestStatus.ready));

  void setCommercialRegister(PlatformFile? file, {required bool isImage}) =>
      emit(
        state.copyWith(
          commercialRegister: file,
          isCommercialRegisterImage: isImage,
          status: RequestStatus.ready,
        ),
      );

  bool get isFormChanged =>
      (state.salonName?.isNotEmpty ?? false) ||
      state.placeGeometry != null ||
      state.logo != null ||
      state.commercialRegister != null ||
      (state.password?.isNotEmpty ?? false) ||
      (state.referralCode?.isNotEmpty ?? false);

  void validatePassword(String? password) {
    final String input = password ?? '';
    final bool isValid =
        input.isNotEmpty &&
        kPasswordRequirements.every(
          (PasswordRequirement req) => req.validator(input),
        );
    emit(
      state.copyWith(
        updatePassword: true,
        password: input,
        isPasswordValid: isValid,
      ),
    );
  }

  void togglePasswordVisibility() =>
      emit(state.copyWith(isPasswordObscure: !state.isPasswordObscure));

  Future<void> submit() async {
    if (!isFormChanged) {
      emit(state.copyWith(status: RequestStatus.initial));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<String, Tuple2<Salon, User>> result = await _repository.submit(
      salonName: state.salonName,
      placeGeometry: state.placeGeometry,
      logo: state.logo,
      commercialRegister: state.commercialRegister,
      password: state.isPasswordValid ? state.password : null,
      referralCode: state.referralCode,
    );
    result.fold(
      (String error) =>
          emit(state.copyWith(status: RequestStatus.failure, error: error)),
      (Tuple2<Salon, User> data) => emit(
        state.copyWith(
          status: RequestStatus.success,
          salon: data.value1,
          user: data.value2,
        ),
      ),
    );
  }
}
