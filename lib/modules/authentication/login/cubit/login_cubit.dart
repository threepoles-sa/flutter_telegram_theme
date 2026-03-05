import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/global.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final UserRepository _userRepository;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;

  LoginCubit({
    required UserRepository userRepository,
    String? currentCountryCode,
  }) : _userRepository = userRepository,
       super(
         LoginState.empty(
           selectedCountry: CountryHelper.getInitialPhoneCountry(),
         ),
       );

  /// Check if the user has password.
  /// return true if the user has password, otherwise return false.
  Future<Either<String, bool>> checkUserPassword() async {
    startLoginProcess();
    return _userRepository
        .isHasPassword(
          dialCode: state.selectedCountry.phoneCode,
          phoneNumber: state.phoneNumber,
        )
        .then(
          (Either<ApiException, bool> value) => value.fold(
            (ApiException l) => Left<String, bool>(l.message),
            (bool hasPassword) => Right<String, bool>(hasPassword),
          ),
        );
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<Either<ApiException, Map<String, dynamic>>> sendOtp() async {
    try {
      // Login user.
      return _userRepository
          .sendOtp(
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: state.phoneNumber,
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) => value.fold(
              (ApiException l) {
                if (!isClosed) {
                  emit(state.copyWith(loginStatus: RequestStatus.failure));
                }
                return Left<ApiException, Map<String, dynamic>>(l);
              },
              (Map<String, dynamic> data) {
                if (!isClosed) {
                  emit(state.copyWith(loginStatus: RequestStatus.success));
                }

                return Right<ApiException, Map<String, dynamic>>(data);
              },
            ),
          );
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(loginStatus: RequestStatus.failure));
      }
      logger.e(error);
      return Left<ApiException, Map<String, dynamic>>(
        ApiException(
          LocaleKeys.error_happened.tr(),
          '400',
          'Unknown Error',
          body: <String, dynamic>{'error': LocaleKeys.error_happened.tr()},
        ),
      );
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    final String digits = PhoneFieldHelper.digitsOnly(
      phoneNumber,
      state.selectedCountry.countryCode,
    );
    final bool valid = PhoneFieldHelper.isValid(
      digits,
      state.selectedCountry.countryCode,
    );

    if (valid) {
      emit(
        state.copyWith(loginStatus: RequestStatus.ready, phoneNumber: digits),
      );
    } else {
      emit(
        state.copyWith(loginStatus: RequestStatus.initial, phoneNumber: digits),
      );
    }
  }

  void startLoginProcess() =>
      emit(state.copyWith(loginStatus: RequestStatus.loading));

  Future<void> login({
    required BuildContext context,
    required String password,
    required bool isViaQuickLogin,
    EventSender? eventSender,
  }) async {
    // Get EventSender from GetIt if not provided
    final EventSender? sender =
        eventSender ??
        (GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null);

    emit(state.copyWith(loginStatus: RequestStatus.loading));
    final Map<String, dynamic> properties = <String, dynamic>{
      'dial_code': state.selectedCountry.phoneCode,
      'phone_number': state.phoneNumber,
      'is_via_quick_login': isViaQuickLogin,
    };

    sender?.addEvent(
      AnalyticsEvent(shareekEventTags.loginAttempt, properties: properties),
    );
    await _userRepository
        .login(
          dialCode: state.selectedCountry.phoneCode,
          phoneNumber: state.phoneNumber,
          verifyVia: isViaQuickLogin ? VerifyVia.device : VerifyVia.password,
          verifyValue: isViaQuickLogin
              ? kIsWeb
                    ? null
                    : await FlutterUdid.consistentUdid.then(
                        (String? value) => value ?? '',
                      )
              : password,
        )
        .then(
          (Either<ApiException, Map<String, dynamic>> value) => value.fold(
            (ApiException l) {
              // Track password_login_failed for password login
              if (!isViaQuickLogin) {
                sender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.passwordLoginFailed,
                    properties: <String, dynamic>{
                      'failure_reason': l.message,
                      'response_code': l.statusCode?.toString() ?? 'UNKNOWN',
                    },
                  ),
                );
              }
              // Note: fingerprint_login_failed is tracked in auth_helper.dart

              CustomSnackBar.error(context, message: l.message);
              if (!isClosed) {
                emit(state.copyWith(loginStatus: RequestStatus.failure));
              }
            },
            (Map<String, dynamic> data) async {
              // Track password_login_success for password login (not fingerprint/quickLogin)
              if (!isViaQuickLogin) {
                sender?.addEvent(
                  AnalyticsEvent(shareekEventTags.passwordLoginSuccess),
                );
              }
              // Note: fingerprint_login_success is tracked in auth_helper.dart before this is called

              await GetIt.I<AppServices>()
                  .signIn(
                    user: User(
                      id: data['data']['id'] ?? '',
                      phoneNumber: state.phoneNumber,
                      name: '',
                      token: data['data']['attributes']['jwt'] ?? '',
                    ),
                    verificationPurpose: VerificationPurpose.login,
                    context: context,
                  )
                  .then((value) async {
                    if (!isClosed) {
                      emit(state.copyWith(loginStatus: RequestStatus.success));
                    }
                    sender?.addRouteToEvent(
                      NavigationBarRoute.name,
                      properties: <String, dynamic>{
                        AppStrings.userId:
                            data['data']['attributes']['user_id'] ?? '',
                        ...properties,
                      },
                    );
                    await context.appRouter.pushAndPopUntil(
                      NavigationBarRoute(
                        onInit: () {
                          final Salon salon =
                              GetIt.I<AppServices>().salon ?? kNullSalon;
                          if (salon.status.isSubscriptionExpired) {
                            CustomBottomSheet.showSubscriptionBottomSheet(
                              context,
                            );
                          }
                        },
                      ),
                      predicate: (Route<dynamic> route) => false,
                    );
                  });
            },
          ),
        );
  }

  void endLoginProcess() {
    if (!isClosed) {
      emit(state.copyWith(loginStatus: RequestStatus.ready));
    }
  }

  void setSelectedCountry(Country? country) {
    if (!isClosed) {
      emit(state.copyWith(selectedCountry: country));
    }
  }
}
