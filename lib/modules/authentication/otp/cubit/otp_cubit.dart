import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  final UserRepository _userRepository;
  final SalonRepository _salonRepository;
  final SubscriptionRepository _subscriptionRepository;
  Timer? timer;
  final VerificationPurpose verificationPurpose;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;
  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  static const int otpTimerDuration = 60;
  final String? newAccountPassword;
  final String? confirmPassword;

  OtpCubit(
    this._salonRepository,
    this._userRepository,
    this._subscriptionRepository, {
    required this.verificationPurpose,
    required String otpCode,
    required String objectId,
    this.newAccountPassword,
    this.confirmPassword,
  }) : super(OtpState(objectId: objectId, sentOtpCode: otpCode));

  /// Changes the status of the button.
  void changeButtonStatus(bool isButtonEnabled) {
    emit(state.copyWith(isButtonEnabled: isButtonEnabled));
  }

  /// Validates the OTP code.
  /// return true if the OTP code is valid, otherwise return false.
  Future<String> validateOtp({
    required String otp,
    required String dialCode,
    required String phoneNumber,
    required BuildContext context,
    Map<String, dynamic>? registrationBody,
    Future<void> Function()? onSuccess,
  }) async {
    String errorMessage = '';
    OtpState otpSate = state.copyWith(requestStatus: RequestStatus.loading);
    emit(otpSate);

    // Track OTP validation attempt
    eventSender?.addEvent(
      AnalyticsEvent(
        shareekEventTags.otpValidationAttempt,
        properties: <String, dynamic>{
          'dial_code': dialCode,
          'phone_number': phoneNumber,
          'verificationPurpose': verificationPurpose.name,
        },
      ),
    );

    try {
      if (verificationPurpose.isRegister) {
        // Defensive: registrationBody may contain MultipartFile instances
        // that were previously finalized. Clone them (if possible) to
        // ensure each request uses a fresh MultipartFile instance.
        final Map<String, dynamic> safeRegistrationBody =
            registrationBody == null
            ? <String, dynamic>{}
            : Map<String, dynamic>.from(registrationBody);

        // Helper to attempt cloning an entry if it exposes `clone()`.
        void tryCloneKey(String key) {
          final dynamic val = safeRegistrationBody[key];
          if (val == null) return;

          try {
            // Use dynamic invocation to avoid hard dependency on MultipartFile type
            final dynamic cloned = val is MultipartFile ? val.clone() : val;
            safeRegistrationBody[key] = cloned;
          } catch (e) {
            // If clone is not supported, leave the original value.
            // This is a best-effort attempt and will be logged for visibility.
            logger.w('Could not clone registrationBody[$key]: $e');
          }
        }

        // Common keys we use for files in the registration flow
        tryCloneKey('image');
        tryCloneKey('commercial_register');

        await _salonRepository
            .verifyRegister(
              otp: otp,
              registrationBody: safeRegistrationBody,
              objectId: state.objectId,
            )
            .then(
              (Either<ApiException, User> value) => value.fold(
                (ApiException l) {
                  errorMessage = l.message;
                  emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                },
                (User user) async {
                  // Updating locale data
                  await GetIt.I<AppServices>().signIn(
                    verificationPurpose: verificationPurpose,
                    context: context,
                    user: user,
                  );

                  try {
                    await onSuccess?.call();
                    emit(
                      otpSate.copyWith(requestStatus: RequestStatus.success),
                    );
                  } catch (exception) {
                    if (exception is ApiException) {
                      errorMessage = exception.message;
                    } else {
                      errorMessage = LocaleKeys.error_happened.tr();
                    }
                    emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                  }
                },
              ),
            );
      } else if (verificationPurpose.isUpdatePassword) {
        await _userRepository
            .verifyUpdatePassword(
              otp: otp,
              password: newAccountPassword ?? '',
              confirmPassword: confirmPassword ?? '',
              objectId: state.objectId,
            )
            .then(
              (Either<ApiException, void> value) => value.fold(
                (ApiException l) {
                  errorMessage = l.message;
                  emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                },
                (void data) async {
                  try {
                    await onSuccess?.call();
                    emit(
                      otpSate.copyWith(requestStatus: RequestStatus.success),
                    );
                  } catch (exception) {
                    if (exception is ApiException) {
                      errorMessage = exception.message;
                    } else {
                      errorMessage = LocaleKeys.error_happened.tr();
                    }
                    emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                  }
                },
              ),
            );
      } else if (verificationPurpose.isUpdateAccount) {
        await _userRepository
            .verifyNewPhoneNumber(dialCode, phoneNumber, otp, state.objectId)
            .then(
              (Either<ApiException, void> value) => value.fold(
                (ApiException l) {
                  errorMessage = l.message;
                  emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                },
                (data) async {
                  try {
                    await onSuccess?.call();
                    emit(
                      otpSate.copyWith(requestStatus: RequestStatus.success),
                    );
                  } catch (exception) {
                    if (exception is ApiException) {
                      errorMessage = exception.message;
                    } else {
                      errorMessage = LocaleKeys.error_happened.tr();
                    }
                    emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                  }
                },
              ),
            );
      } else if (verificationPurpose == VerificationPurpose.webAuth) {
        await _subscriptionRepository
            .verifyWebAuthOtp(
              dialCode: dialCode,
              phoneNumber: phoneNumber,
              otp: otp,
              objectId: state.objectId,
            )
            .then(
              (Either<ApiException, Map<String, dynamic>> value) => value.fold(
                (ApiException l) {
                  errorMessage = l.message;
                  emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                },
                (Map<String, dynamic> data) async {
                  final String? tempPassword =
                      data['data']['attributes']?['temp_password'] as String?;

                  SubscriptionsCubit.setOtpTempPassword(tempPassword);

                  try {
                    await onSuccess?.call();
                    emit(
                      otpSate.copyWith(requestStatus: RequestStatus.success),
                    );
                  } catch (exception) {
                    if (exception is ApiException) {
                      errorMessage = exception.message;
                    } else {
                      errorMessage = LocaleKeys.error_happened.tr();
                    }
                    emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                  }
                },
              ),
            );
      } else {
        await _userRepository
            .verify(
              dialCode: dialCode,
              phoneNumber: phoneNumber,
              verifyValue: otp,
              objectId: state.objectId,
              verifyVia: VerifyVia.phone,
            )
            .then(
              (Either<ApiException, Map<String, dynamic>> value) => value.fold(
                (ApiException l) {
                  errorMessage = l.message;
                  emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                },
                (Map<String, dynamic> data) async {
                  await GetIt.I<AppServices>().signIn(
                    verificationPurpose: verificationPurpose,
                    context: context,
                    user: User(
                      id: data['data']['id'] ?? '',
                      phoneNumber: phoneNumber,
                      name: '',
                      token: data['data']['attributes']['jwt'] ?? '',
                    ),
                  );

                  try {
                    await onSuccess?.call();
                    emit(
                      otpSate.copyWith(requestStatus: RequestStatus.success),
                    );
                  } catch (exception) {
                    if (exception is ApiException) {
                      errorMessage = exception.message;
                    } else {
                      errorMessage = LocaleKeys.error_happened.tr();
                    }
                    emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
                  }
                },
              ),
            );
      }

      // Track OTP validation result
      eventSender?.addEvent(
        AnalyticsEvent(
          errorMessage.isEmpty
              ? ShareekEventTags.instance.otpValidationSuccess
              : ShareekEventTags.instance.otpValidationFailed,
          properties: <String, dynamic>{
            'dial_code': dialCode,
            'phone_number': phoneNumber,
            'verificationPurpose': verificationPurpose.name,
            'screen_name': globalAppRouter.current.name,
            if (errorMessage.isNotEmpty) 'failure_reason': errorMessage,
          },
        ),
      );

      return errorMessage;
    } catch (error, stackTrace) {
      eventSender?.addEvent(
        AnalyticsEvent(
          ShareekEventTags.instance.loginFailed,
          properties: <String, dynamic>{
            'dial_code': dialCode,
            'phone_number': phoneNumber,
            'verificationPurpose': verificationPurpose.name,
            'error': error.toString(),
          },
        ),
      );

      logger.e(
        'Error while validating OTP code',
        error: error,
        stackTrace: stackTrace,
      );
      isClosed
          ? null
          : emit(otpSate.copyWith(requestStatus: RequestStatus.failure));
      return LocaleKeys.error_happened.tr();
    }
  }

  /// Resend the OTP code.
  Future<Either<String, void>> resendOtp({
    required String dialCode,
    required String phoneNumber,
  }) async {
    try {
      emit(state.copyWith(newOtpStatus: RequestStatus.loading));

      if (verificationPurpose.isUpdateAccount) {
        return await _userRepository
            .updatePhoneNumber(dialCode, phoneNumber)
            .then((Either<ApiException, Map<String, dynamic>> value) {
              emit(state.copyWith(newOtpStatus: RequestStatus.ready));

              return value.fold(
                (ApiException l) {
                  logger.e(l);
                  return Left<String, String>(l.message);
                },
                (Map<String, dynamic> r) {
                  final String objectId = r['object_id'];

                  logger.i(r);
                  // Update state with new OTP code
                  emit(
                    state.copyWith(
                      objectId: objectId,
                      sentOtpCode: r['otp'] ?? r['code'],
                      counterSec: otpTimerDuration,
                    ),
                  );

                  // Start timer again
                  startTimer();

                  return const Right<String, void>(null);
                },
              );
            });
      } else if (verificationPurpose.isRegister) {
        return await _salonRepository
            .sendRegistrationOtp(dialCode: dialCode, phoneNumber: phoneNumber)
            .then((Either<ApiException, Map<String, dynamic>> value) {
              emit(state.copyWith(newOtpStatus: RequestStatus.ready));

              return value.fold(
                (ApiException l) {
                  logger.e(l);
                  return Left<String, String>(l.message);
                },
                (Map<String, dynamic> r) {
                  logger.i(r);

                  // Update state with new OTP code
                  emit(
                    state.copyWith(
                      objectId: r['object_id'],
                      sentOtpCode: r['otp'] ?? r['code'],
                      counterSec: otpTimerDuration,
                    ),
                  );

                  // Start timer again
                  startTimer();
                  return const Right<String, void>(null);
                },
              );
            });
      } else {
        return await _userRepository
            .sendOtp(dialCode: dialCode, phoneNumber: phoneNumber)
            .then((Either<ApiException, Map<String, dynamic>> value) {
              emit(state.copyWith(newOtpStatus: RequestStatus.ready));

              return value.fold(
                (ApiException l) {
                  logger.e(l);
                  return Left<String, String>(l.message);
                },
                (Map<String, dynamic> r) {
                  logger.i(r);

                  // Update state with new OTP code
                  emit(
                    state.copyWith(
                      objectId: r['object_id'],
                      sentOtpCode: r['otp'] ?? r['code'],
                      counterSec: otpTimerDuration,
                    ),
                  );

                  // Start timer again
                  startTimer();
                  return const Right<String, void>(null);
                },
              );
            });
      }
    } catch (error) {
      logger.e(error);
      emit(state.copyWith(newOtpStatus: RequestStatus.failure));

      return Left<String, String>(LocaleKeys.error_happened.tr());
    }
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!isClosed) {
        if (timer.tick >= otpTimerDuration) {
          timer.cancel();
          emit(state.copyWith(counterSec: 0));
        } else {
          emit(state.copyWith(counterSec: otpTimerDuration - timer.tick));
        }
      }
    });
  }

  @override
  Future<void> close() async {
    // Cancel the timer if it is still running
    timer?.cancel();

    return super.close();
  }
}
