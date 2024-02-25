import 'dart:io';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/file_picker_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/routes/app_router.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final UserRepository _userRepository;
  final SalonRepository _salonRepository;

  RegisterCubit(this._salonRepository, this._userRepository)
      : super(const RegisterState());

  /// Load salon logo
  ///
  /// param: [File] salonLogo
  void salonLogoChanged(salonLogo) =>
      emit(state.copyWith(salonLogo: salonLogo));

  /// Load commercial register
  ///
  /// param: commercialRegister
  void commercialRegisterChanged(commercialRegister) => emit(
        state.copyWith(
          clearCommercialRegister: commercialRegister == null,
          commercialRegister: commercialRegister,
        ),
      );

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
  void addressChanged({
    required Placemark address,
    required PlaceGeometry placeGeometry,
  }) =>
      emit(
        state.copyWith(
          address: address,
          placeGeometry: placeGeometry,
        ),
      );

  /// Change password visibility
  void changePasswordVisibility() =>
      emit(state.copyWith(isPasswordVisible: !state.isPasswordObscure));

  /// Validate salon name
  void validateSalonName(String? salonName) {
    if (salonName == null || salonName.length <= 3) {
      emit(
        state.copyWith(
          isSalonNameValid: false,
          salonName: salonName,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isSalonNameValid: true,
          salonName: salonName,
        ),
      );
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.length < 12) {
      emit(
        state.copyWith(
          isPhoneNumberValid: false,
          phoneNumber: phoneNumber?.replaceFirst('966', '0'),
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPhoneNumberValid: true,
          phoneNumber: phoneNumber,
        ),
      );
    }
  }

  /// Validate password
  void validatePassword(String? password) {
    if (password == null ||
        password.length < 8 ||
        password.contains(RegExp(r'\s'))) {
      emit(
        state.copyWith(
          isPasswordValid: false,
          password: password,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPasswordValid: true,
          password: password,
        ),
      );
    }
  }

  /// Update current focus node.
  /// if [currentFocusNode] is null, the current focus node will be cleared.
  void updateCurrentFocusNode(String? currentFocusNode) => emit(
        state.copyWith(
          currentFocusNode: currentFocusNode,
          clearCurrentFocusNode: currentFocusNode == null,
        ),
      );

  /// Register salon
  /// params:
  /// - context [BuildContext] is required to show error snackbar and push to OTP screen.
  /// - salonLogo [PlatformFile] is optional. Is used here to avoid 'The MultipartFile has already been finalized.'
  /// - commercialRegister [PlatformFile] is optional. Is used here to avoid 'The MultipartFile has already been finalized.'
  Future<void> registerSalon(
    BuildContext context, {
    PlatformFile? salonLogo,
    PlatformFile? commercialRegister,
  }) async {
    if (!state.isFormValid) {
      // String message = '';

      /// There is an error in the form. Check if salon name, phone number and password are valid.
      validatePassword(state.password);
      validatePhoneNumber(state.phoneNumber);
      validateSalonName(state.salonName);

      // /// There is an error in the form. Check if commercial register and location are valid.
      // if (state.commercialRegister == null) {
      //   message = '* ${LocaleKeys.you_should_attache_commercial_register.tr()}';
      // }
      // if (state.address == null) {
      //   message =
      //       '$message\n* ${LocaleKeys.you_should_select_salon_location_on_map.tr()}';
      // }
      //
      // if (message.isNotEmpty) {
      //   CustomSnackBar.warning(context, message: message, duration: 10.seconds);
      // }

      return;
    }
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    try {
      // TODO: Complete this step after API integration
      // Start the registration process
      await _salonRepository
          .register(
            phoneNumber: state.phoneNumber ?? '',
            password: state.password ?? '',
            name: state.salonName ?? '',
            placeGeometry: state.placeGeometry,
            salonLogo: await salonLogo?.createMultipartFile(),
            commercialRegister: await commercialRegister?.createMultipartFile(),
          )
          .then(
            (Either<ApiException, bool> value) => value.fold((ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
            }, (bool r) async {
              // Send OTP to the user
              await _userRepository
                  .login(
                    isSpecialist: false,
                    phoneNumber: state.phoneNumber ?? '',
                  )
                  .then(
                    (Either<ApiException, String> value) => value.fold(
                      (ApiException l) {
                        emit(
                          state.copyWith(
                            requestStatus: RequestStatus.failure,
                          ),
                        );
                        context.showErrorSnackBar(message: l.message);
                      },
                      (String otp) {
                        context.appRouter.push(
                          OtpRoute(
                            isUserSpecialist: false,
                                      verificationPurpose: VerificationPurpose.register,
                            phoneNumber: state.phoneNumber ?? '',
                            otp: otp,
                          ),
                        );
                      },
                    ),
                  );

              emit(state.copyWith(requestStatus: RequestStatus.success));
            }),
          );
    } catch (e) {
      logger.e(e);
      context.showErrorSnackBar(message: e.toString());
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
