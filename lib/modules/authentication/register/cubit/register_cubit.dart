import 'dart:io';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:world_countries/world_countries.dart' hide Country;

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final UserRepository _userRepository;
  final SalonRepository _salonRepository;

  RegisterCubit(this._salonRepository, this._userRepository)
      : super(
          RegisterState(
            selectedCountry: Country.parse(
              DeviceHelper.getCurrentLocale()?.countryCode ?? 'SA',
            ),
          ),
        );

  /// Load salon logo
  ///
  /// param: [File] salonLogo
  void salonLogoChanged(PlatformFile salonLogo) =>
      emit(state.copyWith(salonLogo: salonLogo));

  /// Load commercial register
  ///
  /// param: commercialRegister
  void commercialRegisterChanged(PlatformFile? commercialRegister) => emit(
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
    final int phoneNumberLength =
        state.selectedCountry.intlCountry?.maxLength ?? 0;

    final String? input = phoneNumber?.trim(); // Trim input
    if (input == null || input.length != phoneNumberLength) {
      emit(
        state.copyWith(
          isPhoneNumberValid: false,
          phoneNumber: input,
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

  void setSelectedCountry(Country? country) => emit(
        state.copyWith(
          selectedCountry: country,
        ),
      );

  /// Validate password
  void validatePassword(String? password) {
    final String? input = password?.trim(); // Trim input
    if (input == null || input.length < 8 || input.contains(RegExp(r'\s'))) {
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
  Future<void> registerSalon(BuildContext context) async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    try {
      // Start the registration process
      MultipartFile? salonLogo;
      MultipartFile? commercialRegister;

      await Future.wait(<Future<MultipartFile>>[
        if (state.salonLogo != null)
          state.salonLogo!.createMultipartFile().then(
                (MultipartFile file) => salonLogo = file,
              ),
        if (state.commercialRegister != null)
          state.commercialRegister!.createMultipartFile().then(
                (MultipartFile file) => commercialRegister = file,
              ),
      ]);

      // Extract currency by country code
      final String countryCode = state.selectedCountry.countryCode;
      final WorldCountry fiatCountry =
          WorldCountry.fromCodeShort(countryCode ?? 'SA');
      final Currency? currency = fiatCountry.currencies?.firstOrNull;

      await _salonRepository
          .register(
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: state.phoneNumber ?? '',
            password: state.password ?? '',
            name: state.salonName ?? '',
            placeGeometry: state.placeGeometry,
            salonLogo: salonLogo,
            commercialRegister: commercialRegister,
            currency: currency?.code ?? 'USD',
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
                    dialCode: state.selectedCountry.phoneCode,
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
                          dialCode: state.selectedCountry.phoneCode,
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
    } catch (e, s) {
      logger.e('Error while registering salon', error: e, stackTrace: s);
      if (context.mounted) {
        context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      }
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
