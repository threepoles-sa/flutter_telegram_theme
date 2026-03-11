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
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:world_countries/world_countries.dart' hide Country;

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  /// Optional organization ID for new branch creation
  final String? organizationId;
  final SalonRepository _salonRepository;
  final EventSender? eventSender;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;
  final VoidCallback? onRegistrationComplete;
  final OnboardingFlowType flowType;

  /// Callback to validate step 1 form (RegisterStep1Screen)
  bool Function()? validateStep1;

  /// Callback to validate step 2 form (RegisterStep2Screen)
  bool Function()? validateStep2;

  RegisterCubit(
    this._salonRepository, {
    this.eventSender,
    this.onRegistrationComplete,
    this.flowType = OnboardingFlowType.standard,
    this.organizationId,
    String? initialOrganizationName,
    String? initialCountryCode,
    String? initialPhoneNumber,
  }) : super(
         RegisterState(
           selectedCountry: initialCountryCode.isNotBlank
               ? CountryParser.parsePhoneCode(initialCountryCode ?? '966')
               : CountryHelper.getInitialPhoneCountry(),
           phoneNumber: initialPhoneNumber,
           flowType: flowType,
           organizationName: initialOrganizationName,
         ),
       ) {
    // if we are creating a branch within existing organization, fetch its name
    // only when no name was supplied by the caller.
    if (organizationId != null && initialOrganizationName == null) {
      _loadOrganizationName();
    }
    if (initialPhoneNumber.isNotBlank) {
      validatePhoneNumber(initialPhoneNumber);
    }
  }

  /// Internal helper to fetch organization name based on [organizationId].
  Future<void> _loadOrganizationName() async {
    try {
      final Either<ApiException, List<Organization>> maybeOrgs =
          await _salonRepository.getOrganizations();
      maybeOrgs.fold((_) {}, (List<Organization> orgs) {
        final Organization? org = orgs.firstWhereOrNull(
          (Organization o) => o.id == organizationId,
        );
        if (org != null) {
          emit(state.copyWith(organizationName: org.name));
        }
      });
    } catch (_) {}
  }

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

  /// Update user name
  void userNameChanged(String? value) =>
      emit(state.copyWith(userName: value?.trim()));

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
    final String? input = phoneNumber?.trim();
    final String digits = PhoneFieldHelper.digitsOnly(
      input ?? '',
      state.selectedCountry.countryCode,
    );
    final bool valid = PhoneFieldHelper.isValid(
      digits,
      state.selectedCountry.countryCode,
    );
    emit(state.copyWith(isPhoneNumberValid: valid, phoneNumber: digits));
  }

  void setSelectedCountry(Country? country) =>
      emit(state.copyWith(selectedCountry: country));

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
    // Handle new branch/organization flows differently
    if (flowType == OnboardingFlowType.newBranch) {
      await _createNewBranch(context);
      return;
    }

    if (flowType == OnboardingFlowType.newOrganization) {
      await _createNewOrganization(context);
      return;
    }

    // Standard registration flow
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
        'name': state.userName,
        'salon_name': state.salonName,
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
                // Track create_new_salon_generate_otp_failed with actual error details
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.createNewSalonGenerateOtpFailed,
                    properties: <String, dynamic>{
                      'failure_reason': l.message,
                      'response_code': l.statusCode?.toString() ?? 'UNKNOWN',
                    },
                  ),
                );
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                context.showErrorSnackBar(message: l.message);
                // ignore: always_specify_types
              },
              (Map<String, dynamic> data) async {
                // Track create_new_salon_generate_otp_success
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.createNewSalonGenerateOtpSuccess,
                  ),
                );
                logger.i('Salon registered successfully');

                // Store OTP data in state instead of pushing route
                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    otpDialCode: state.selectedCountry.phoneCode,
                    otpPhoneNumber: state.phoneNumber ?? '',
                    otpCode: data['otp'] ?? data['code'] ?? '',
                    otpObjectId: data['object_id'] ?? '',
                    registrationRequestBody: requestBody,
                  ),
                );
              },
            ),
          );
    } catch (e, s) {
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.createNewSalonGenerateOtpFailed,
          properties: <String, dynamic>{
            'failure_reason': e.toString(),
            'response_code': 'EXCEPTION',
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

  /// Complete registration after OTP validation
  /// Should be called from the onboarding flow after OTP is successfully validated
  Future<void> completeRegistration() async {
    // Update opening hours after registration
    await _updateOpeningHoursAfterRegistration();

    // Call the registration complete callback
    onRegistrationComplete?.call();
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

          await salonRepository.updateWorkingHours(state.weekDays!);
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

  /// Create a new branch within an existing organization
  Future<void> _createNewBranch(BuildContext context) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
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

      final Either<ApiException, dynamic> result = await _salonRepository
          .createBranch(
            name: state.salonName ?? '',
            organizationId: organizationId ?? '',
            placeGeometry: state.placeGeometry,
            salonLogo: salonLogo,
            commercialRegister: commercialRegister,
            countryCode: state.selectedCountry.countryCode,
          );

      result.fold(
        (ApiException error) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
          if (context.mounted) {
            context.showErrorSnackBar(message: error.message);
          }
        },
        (dynamic salon) {
          emit(state.copyWith(requestStatus: RequestStatus.success));
          if (context.mounted) {
            context.showSuccessSnackBar(
              message: LocaleKeys.branch_created_successfully.tr(),
            );
          }
          onRegistrationComplete?.call();
        },
      );
    } catch (e, s) {
      logger.e('Error while creating branch', error: e, stackTrace: s);
      if (context.mounted) {
        context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      }
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Create a new organization
  Future<void> _createNewOrganization(BuildContext context) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      MultipartFile? orgImage;

      if (state.salonLogo != null) {
        orgImage = await state.salonLogo!.createMultipartFile();
      }

      final AppServices appServices = GetIt.I.get<AppServices>();

      // Prefer salon country where available, otherwise use the selected phone country.
      // Default to 'SA' when no country is available.
      String effectiveCountryCode =
          appServices.salon?.countryCode?.isNotBlank == true
          ? appServices.salon!.countryCode!
          : (state.selectedCountry.countryCode.isNotBlank
                ? state.selectedCountry.countryCode
                : 'SA');

      // Resolve currency code from effective country (fallback to selected country's currency or SAR).
      // Default to 'SAR' when resolution fails.
      String resolvedCurrencyCode = 'SAR';
      try {
        final WorldCountry fiatCountry = WorldCountry.fromCodeShort(
          effectiveCountryCode,
        );
        resolvedCurrencyCode =
            fiatCountry.currencies?.firstOrNull?.code ?? 'SAR';
      } catch (_) {
        try {
          final WorldCountry fallback = WorldCountry.fromCodeShort(
            state.selectedCountry.countryCode,
          );
          resolvedCurrencyCode =
              fallback.currencies?.firstOrNull?.code ?? 'SAR';
        } catch (_) {
          resolvedCurrencyCode = 'SAR';
        }
      }

      final Either<ApiException, dynamic> result = await _salonRepository
          .createOrganization(
            name: state.salonName ?? '',
            image: orgImage,
            countryCode: effectiveCountryCode,
            currencyCode: resolvedCurrencyCode,
          );

      result.fold(
        (ApiException error) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
          if (context.mounted) {
            context.showErrorSnackBar(message: error.message);
          }
        },
        (dynamic organization) {
          emit(state.copyWith(requestStatus: RequestStatus.success));
          if (context.mounted) {
            context.showSuccessSnackBar(
              message: LocaleKeys.organization_created_successfully.tr(),
            );
          }
          onRegistrationComplete?.call();
        },
      );
    } catch (e, s) {
      logger.e('Error while creating organization', error: e, stackTrace: s);
      if (context.mounted) {
        context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      }
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
