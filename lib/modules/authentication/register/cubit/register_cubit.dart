import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/file_picker_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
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
    final String? input = salonName?.trim(); // Trim input
    if (input == null || input.length <= 3) {
      emit(
        state.copyWith(
          isSalonNameValid: false,
          salonName: input,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isSalonNameValid: true,
          salonName: input,
        ),
      );
    }
  }
  
  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String? phoneNumber) {
    final String? input = phoneNumber?.trim(); // Trim input
    if (input == null || input.length < 13) {
      emit(
        state.copyWith(
          isPhoneNumberValid: false,
          phoneNumber: input ?? '',
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPhoneNumberValid: true,
          phoneNumber: input,
        ),
      );
    }
  }
  
  /// Validate password
  void validatePassword(String? password) {
    final String? input = password?.trim(); // Trim input
    if (input == null ||
        input.length < 8 ||
        input.contains(RegExp(r'\s'))) {
      emit(
        state.copyWith(
          isPasswordValid: false,
          password: input,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPasswordValid: true,
          password: input,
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
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    try {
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
              logger.i('Salon registered successfully');
              // Send OTP to the user
              await _userRepository
                  .sendOtp(
                    userRole: UserRole.admin,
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
                      (String otp) => context.appRouter.push(
                          OtpRoute(
                            userRole: UserRole.admin,
                            verificationPurpose: VerificationPurpose.register,
                            phoneNumber: state.phoneNumber ?? '',
                            otp: otp,
                            onOtpValidated: () async {},
                          ),
                        ),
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
