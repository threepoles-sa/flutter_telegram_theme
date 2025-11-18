import 'dart:io';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/password_requirement.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:world_countries/world_countries.dart' hide Country;

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final SalonRepository _salonRepository;
  final EventSender? eventSender;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;
  final VoidCallback? onRegistrationComplete;

  /// Callback to validate step 1 form (RegisterStep1Screen)
  bool Function()? validateStep1;

  /// Callback to validate step 2 form (RegisterStep2Screen)
  bool Function()? validateStep2;

  RegisterCubit(
    this._salonRepository, {
    this.eventSender,
    this.onRegistrationComplete,
    String? initialCountryCode,
    String? initialPhoneNumber,
  }) : super(
         RegisterState(
           selectedCountry: initialCountryCode.isNotBlank
               ? CountryParser.parsePhoneCode(initialCountryCode ?? '966')
               : CountryHelper.getInitialPhoneCountry(),
           phoneNumber: initialPhoneNumber,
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
  /// - [List<WeekDay>] weekDays (optional opening hours from place picker)
  void addressChanged({
    required Placemark address,
    required PlaceGeometry placeGeometry,
    List<WeekDay>? weekDays,
  }) => emit(
    state.copyWith(
      address: address,
      placeGeometry: placeGeometry,
      weekDays: weekDays,
    ),
  );

  /// Change password visibility
  void changePasswordVisibility() =>
      emit(state.copyWith(isPasswordVisible: !state.isPasswordObscure));

  /// Validate salon name
  void validateSalonName(String? salonName) {
    final String? input = salonName?.trim();
    if (input == null || input.length < 3) {
      emit(state.copyWith(isSalonNameValid: false, salonName: input));
    } else {
      emit(state.copyWith(isSalonNameValid: true, salonName: input));
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String? phoneNumber) {
    final int phoneNumberLength =
        state.selectedCountry.intlCountry?.maxLength ?? 0;

    final String? input = phoneNumber?.trim(); // Trim input
    if (input == null || input.length != phoneNumberLength) {
      emit(state.copyWith(isPhoneNumberValid: false, phoneNumber: input));
    } else {
      emit(state.copyWith(isPhoneNumberValid: true, phoneNumber: input));
    }
  }

  void setSelectedCountry(Country? country) =>
      emit(state.copyWith(selectedCountry: country));

  /// Validate password
  void validatePassword(String? password) {
    final String input = password ?? '';

    // Evaluate password against the shared requirements list
    final bool isValid =
        input.isNotEmpty &&
        kPasswordRequirements.every(
          (PasswordRequirement req) => req.validator(input),
        );

    emit(
      state.copyWith(
        updatePassword: true,
        isPasswordValid: isValid,
        password: input,
      ),
    );
  }

  /// Update current focus node.
  /// if [currentFocusNode] is null, the current focus node will be cleared.
  void updateCurrentFocusNode(String? currentFocusNode) => emit(
    state.copyWith(
      currentFocusNode: currentFocusNode,
      clearCurrentFocusNode: currentFocusNode == null,
    ),
  );

  /// Update referral code
  void updateReferralCode(String? referralCode) {
    final String? trimmed = referralCode?.trim();
    final bool isValid = _validateReferralCode(trimmed);
    emit(state.copyWith(referralCode: trimmed, isReferralCodeValid: isValid));
  }

  /// Validate referral code
  bool _validateReferralCode(String? value) {
    // If empty, it's valid (optional field)
    if (value == null || value.isEmpty) {
      return true;
    }
    // Must be at least 10 characters
    if (value.length < 10) {
      return false;
    }
    return true;
  }

  /// Register salon
  /// params:
  /// - context [BuildContext] is required to show error snackbar and push to OTP screen.
  /// - salonLogo [PlatformFile] is optional. Is used here to avoid 'The MultipartFile has already been finalized.'
  /// - commercialRegister [PlatformFile] is optional. Is used here to avoid 'The MultipartFile has already been finalized.'
  Future<void> registerSalon(BuildContext context) async {
    eventSender?.addEvent(
      AnalyticsEvent(
        shareekEventTags.registrationAttempt,
        properties: <String, dynamic>{
          'phone': state.phoneNumber,
          'dial_code': state.selectedCountry.phoneCode,
          'country': state.selectedCountry.countryCode,
        },
      ),
    );
    emit(state.copyWith(requestStatus: RequestStatus.loading));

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
      final WorldCountry fiatCountry = WorldCountry.fromCodeShort(countryCode);
      final Currency? currency = fiatCountry.currencies?.firstOrNull;

      final Map<String, dynamic> requestBody = <String, dynamic>{
        'mobile_number': state.phoneNumber,
        'mobile_country_code': state.selectedCountry.phoneCode,
        'country_code': state.selectedCountry.countryCode,
        'password': state.password,
        'name': state.salonName,
        'salon': state.salonName,
        'currency': currency?.code ?? 'USD',

        // Salon location parameters
        if (state.placeGeometry != null)
          'location':
              '${state.placeGeometry!.latitude},${state.placeGeometry!.longitude},${state.placeGeometry!.geohash},${state.placeGeometry!.countryCode},${state.placeGeometry!.cityCode},${state.placeGeometry!.addressAr?.replaceAll(',', ' ')}',

        // Referral code
        if (state.referralCode != null && state.referralCode!.isNotEmpty)
          'referral_code': state.referralCode,

        // Files
        if (salonLogo != null) 'image': salonLogo,

        if (commercialRegister != null)
          'commercial_register': commercialRegister,
      };

      await _salonRepository
          .sendRegistrationOtp(
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: state.phoneNumber ?? '',
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) => value.fold(
              (ApiException l) {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.registrationFailed,
                    properties: <String, dynamic>{
                      'phone': state.phoneNumber,
                      'dial_code': state.selectedCountry.phoneCode,
                      'country': state.selectedCountry.countryCode,
                      'error': l.message,
                    },
                  ),
                );
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                context.showErrorSnackBar(message: l.message);
                // ignore: always_specify_types
              },
              (Map<String, dynamic> data) async {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.registrationSuccess,
                    properties: <String, dynamic>{
                      'phone': state.phoneNumber,
                      'dial_code': state.selectedCountry.phoneCode,
                      'country': state.selectedCountry.countryCode,
                    },
                  ),
                );
                logger.i('Salon registered successfully');

                context.appRouter.push(
                  OtpRoute(
                    verificationPurpose: VerificationPurpose.register,
                    dialCode: state.selectedCountry.phoneCode,
                    registrationRequestBody: requestBody,
                    phoneNumber: state.phoneNumber ?? '',
                    otp: data['otp'] ?? data['code'] ?? '',
                    objectId: data['object_id'] ?? '',
                    onOtpValidated: () async {
                      // Update opening hours after registration
                      await _updateOpeningHoursAfterRegistration();

                      onRegistrationComplete!.call();
                    },
                  ),
                );

                emit(state.copyWith(requestStatus: RequestStatus.success));
              },
            ),
          );
    } catch (e, s) {
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.registrationFailed,
          properties: <String, dynamic>{
            'phone': state.phoneNumber,
            'dial_code': state.selectedCountry.phoneCode,
            'country': state.selectedCountry.countryCode,
            'error': e.toString(),
          },
        ),
      );
      logger.e('Error while registering salon', error: e, stackTrace: s);
      if (context.mounted) {
        context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      }
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  Future<void> _updateOpeningHoursAfterRegistration() async {
    if (state.weekDays != null && state.weekDays!.isNotEmpty) {
      try {
        final AppServices appServices = GetIt.I<AppServices>();
        final String? actualUserId = appServices.user?.id;
        final String? actualSalonId = appServices.salon?.id;

        if (actualUserId != null && actualSalonId != null) {
          final SalonRepository salonRepository = SalonRepository(
            userId: actualUserId,
            salonId: actualSalonId,
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          );

          await salonRepository.updateOpeningHours(state.weekDays!);
          logger.i('Opening hours updated successfully after registration');

          if (appServices.salon != null) {
            await appServices.updateSalon(
              appServices.salon!.copyWith(weekDays: state.weekDays!),
              updateSettings: false,
            );
            logger.i('Salon object updated with new opening hours');
          }
        } else {
          logger.w('Cannot update opening hours: missing user ID or salon ID');
        }
      } catch (e) {
        logger.e('Failed to update opening hours after registration: $e');
      }
    }
  }
}
