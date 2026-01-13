import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_terminal_sdk/models/data/purchase_response.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/pos_profile_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:uuid/uuid.dart';

/// Service class to handle payment operations for reservations.
/// Can be used independently across different modules.
class PaymentService {
  PaymentService._();

  static final PaymentService _instance = PaymentService._();
  static PaymentService get instance => _instance;

  // Lazy-loaded dependencies
  PosRepository get _posRepository => GetIt.I<PosRepository>();
  ReservationRepository get _reservationRepository =>
      GetIt.I<ReservationRepository>();
  AppServices get _appServices => GetIt.I<AppServices>();

  NearpayHelper? get _nearpayHelper => GetIt.I.getSafe<NearpayHelper>();

  /// Processes NearPay payment for a reservation.
  ///
  /// This method handles:
  /// 1. Authentication with NearPay if needed
  /// 2. Binding transaction UUID with reservation
  /// 3. Creating NearPay purchase request
  /// 4. Managing loading indicators during the process
  ///
  /// Returns:
  /// - `null` on successful payment
  /// - Error message string on failure
  Future<String?> processNearPayPayment({
    required BuildContext context,
    required Reservation reservation,
    VoidCallback? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(PurchaseResponse response)? onSendTransactionCompleted,
    Duration? timeout,
  }) async {
    // Show loading indicator as the first step
    Completer<void>? loadingCompleter;

    // Only show loading indicator if context is valid and mounted
    if (context.mounted) {
      try {
        // Create a new completer for managing the loading indicator
        loadingCompleter = Completer<void>();

        // Show the loading indicator immediately at the start
        CustomBottomSheet.showLoadingIndicator(
          context,
          message: LocaleKeys.preparing_payment_request.tr(),
          onLoading: (BuildContext sheetContext) async =>
              loadingCompleter?.future ?? Future<void>.value(),
        );
      } catch (e, s) {
        logger.e(
          'Error showing payment loading indicator',
          error: e,
          stackTrace: s,
        );
      }
    }

    // Helper function to close the loading indicator safely
    Future<void> closeLoadingIndicator() async {
      try {
        if (loadingCompleter != null && !loadingCompleter.isCompleted) {
          loadingCompleter.complete();
          await Future<void>.delayed(kTransitionDuration);
        }
      } catch (_) {}
    }

    // Wrap callbacks so we always dismiss the loading indicator on terminal
    // events (success/failure/finish), even if the NearPay SDK future hangs.
    void wrappedFailure(String message) {
      unawaited(closeLoadingIndicator());
      onSendTransactionFailure?.call(message);
    }

    void wrappedSuccess(PurchaseResponse response) {
      unawaited(closeLoadingIndicator());
      onSendTransactionCompleted?.call(response);
    }

    void wrappedReaderFinished() {
      unawaited(closeLoadingIndicator());
      onReaderFinished?.call();
    }

    final Duration effectiveTimeout = timeout ?? const Duration(minutes: 3);

    try {
      // Step 1: Ensure NearPay is initialized
      final String? initError = await _ensureNearpayInitialized().timeout(
        effectiveTimeout,
        onTimeout: () => LocaleKeys.payment_was_not_completed.tr(),
      );

      if (initError != null || _nearpayHelper == null) {
        logger.e('NearPay initialization error: $initError');
        await closeLoadingIndicator();
        final String errorToReturn =
            initError ??
            LocaleKeys.you_dont_have_permission_to_use_this_feature.tr();
        onSendTransactionFailure?.call(errorToReturn);
        return errorToReturn;
      }

      // Step 2: Get POS profile for authentication
      final String? ownerPhoneNumber = await _getOwnerPhoneNumber().timeout(
        effectiveTimeout,
        onTimeout: () => null,
      );

      if (ownerPhoneNumber == null) {
        logger.e('Owner phone number not found');
        await closeLoadingIndicator();
        onSendTransactionFailure?.call(
          LocaleKeys.you_dont_have_permission_to_use_this_feature.tr(),
        );
        return LocaleKeys.you_dont_have_permission_to_use_this_feature.tr();
      }

      // Step 3: Authenticate user with NearPay if needed
      final String? authError =
          await _authenticateNearPayUser(context, ownerPhoneNumber).timeout(
            effectiveTimeout,
            onTimeout: () => LocaleKeys.payment_was_not_completed.tr(),
          );

      logger.i('NearPay user authenticated error: $authError');

      if (authError != null) {
        await closeLoadingIndicator();
        onSendTransactionFailure?.call(authError);
        return authError;
      }

      // Step 4: Bind reservation ID with Transaction UUID
      final Either<String, String> transactionIdResult =
          await _bindTransactionUuidWithReservation(
            reservationId: reservation.id ?? '',
          ).timeout(
            effectiveTimeout,
            onTimeout: () =>
                Left<String, String>(LocaleKeys.payment_was_not_completed.tr()),
          );

      if (transactionIdResult.isLeft()) {
        await closeLoadingIndicator();
        final String transactionIdError = transactionIdResult.swap().getOrElse(
          () => LocaleKeys.error_happened.tr(),
        );
        onSendTransactionFailure?.call(transactionIdError);
        return transactionIdError;
      }

      // Step 5: Create NearPay purchase request
      return await _createNearPayPurchaseRequest(
        context: context,
        transactionUuid: transactionIdResult.getOrElse(() => ''),
        amount: reservation.totalPriceCredit,
        onSendTransactionFailure: wrappedFailure,
        onSendTransactionCompleted: wrappedSuccess,
        onReaderFinished: wrappedReaderFinished,
        onReaderDisplayed: () => closeLoadingIndicator(),
        closeLoadingIndicator: closeLoadingIndicator,
      ).timeout(
        effectiveTimeout,
        onTimeout: () async {
          await closeLoadingIndicator();
          final String errorMessage = LocaleKeys.payment_was_not_completed.tr();
          wrappedFailure(errorMessage);
          return errorMessage;
        },
      );
    } catch (e) {
      closeLoadingIndicator(); // Ensure loading indicator is closed on any error
      final String errorMessage = LocaleKeys.error_happened.tr();
      wrappedFailure(errorMessage);
      return errorMessage;
    }
  }

  /// Initializes NearPay system and checks readiness.
  ///
  /// Returns:
  /// - `true` if NearPay is ready to use
  /// - `false` if initialization failed or permissions are missing
  Future<bool> initializeNearPay() async {
    try {
      final String? initError = await _ensureNearpayInitialized();
      return initError == null && _nearpayHelper != null;
    } catch (e, s) {
      logger.e('Error initializing NearPay', error: e, stackTrace: s);
      return false;
    }
  }

  /// Checks if the current device is registered as a POS device.
  ///
  /// Returns:
  /// - `true` if device is registered as POS
  /// - `false` if not registered or error occurred
  Future<bool> isCurrentDevicePos({required BuildContext context}) async {
    try {
      // Web doesn't support POS functionality
      if (kIsWeb) {
        return false;
      }

      if (!Platform.isAndroid) {
        return false;
      }

      final String? deviceId = _appServices.deviceId;
      if (deviceId == null) {
        return false;
      }
      // Get POS profile required by initNearPay
      final PosProfile? posProfile = await _getPosProfile();
      if (posProfile == null ||
          !posProfile.status.isActive ||
          posProfile.nearPayCountry == null) {
        logger.w('POS profile not available for NearPay initialization');
        return false;
      }

      // Prepare futures: initialize NearPay (no-op if already initialized)
      final Future<String?> initFuture =
          (_nearpayHelper?.isNearpayInitialized == true)
          ? Future.value(null)
          : _ensureNearpayInitialized();

      // Query repository for device POS status in parallel
      final Future<Either<ApiException, DeviceModel>> deviceFuture =
          _posRepository.isCurrentDevicePos(deviceId);

      // Run both futures in parallel to reduce waiting time
      final List<dynamic> results = await Future.wait<dynamic>(
        <Future<dynamic>>[initFuture, deviceFuture],
      );

      final String? initError = results[0] as String?;
      final Either<ApiException, DeviceModel> deviceEither =
          results[1] as Either<ApiException, DeviceModel>;

      if (initError != null) {
        logger.i('NearPay helper initialization failed: $initError');
        return false;
      }

      // Double-check helper initialization after the attempt
      if (_nearpayHelper?.isNearpayInitialized != true) {
        logger.i('NearPay helper is not initialized after attempt');
        return false;
      }

      return deviceEither.fold(
        (ApiException error) => false,
        (DeviceModel device) => device.isSelected,
      );
    } catch (e, s) {
      logger.e('Error checking POS status', error: e, stackTrace: s);
      return false;
    }
  }

  /// Handles the complete payment retry flow for pending reservations.
  ///
  /// This includes:
  /// 1. Initializing NearPay if needed
  /// 2. Processing the payment
  /// 3. Updating reservation status on success
  ///
  /// Returns:
  /// - `PaymentResult.success` on successful payment
  /// - `PaymentResult.failure` with error message on failure
  /// - `PaymentResult.initializationFailed` if NearPay setup failed
  Future<PaymentResult> retryPaymentForReservation({
    required BuildContext context,
    required Reservation reservation,
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final Completer<PaymentResult> resultCompleter = Completer<PaymentResult>();

    try {
      // Initialize NearPay first
      final bool isInitialized = await initializeNearPay();

      if (!isInitialized) {
        return PaymentResult.initializationFailed(
          LocaleKeys.you_dont_have_permission_to_use_this_feature.tr(),
        );
      }

      // IMPORTANT: Do not await the NearPay SDK Future here.
      // Some SDK paths can invoke callbacks but never complete the Future,
      // which would keep the UI loading forever. We complete based on callbacks.
      unawaited(
        processNearPayPayment(
              context: context,
              reservation: reservation,
              timeout: timeout,
              // onReaderFinished: () {
              //   Future<void>.delayed(const Duration(seconds: 3), () {
              //     if (!resultCompleter.isCompleted) {
              //       resultCompleter.complete(
              //         PaymentResult.failure(
              //           LocaleKeys.payment_was_not_completed.tr(),
              //         ),
              //       );
              //     }
              //   });
              // },
              onSendTransactionFailure: (String message) {
                if (!resultCompleter.isCompleted) {
                  resultCompleter.complete(PaymentResult.failure(message));
                }
              },
              onSendTransactionCompleted: (PurchaseResponse response) {
                if (!resultCompleter.isCompleted) {
                  resultCompleter.complete(const PaymentResult.success());
                }
              },
            )
            .then((String? paymentError) {
              // Fallback: handle immediate errors returned without callbacks.
              if (!resultCompleter.isCompleted) {
                if (paymentError == null) {
                  resultCompleter.complete(const PaymentResult.success());
                } else {
                  resultCompleter.complete(PaymentResult.failure(paymentError));
                }
              }
            })
            .catchError((Object e, StackTrace s) {
              logger.e(
                'Unhandled error in processNearPayPayment',
                error: e,
                stackTrace: s,
              );
              if (!resultCompleter.isCompleted) {
                resultCompleter.complete(
                  PaymentResult.failure(LocaleKeys.error_happened.tr()),
                );
              }
            }),
      );

      return await resultCompleter.future.timeout(
        // Slight buffer over the NearPay timeout.
        timeout + const Duration(seconds: 5),
        onTimeout: () =>
            PaymentResult.failure(LocaleKeys.payment_was_not_completed.tr()),
      );
    } catch (e, s) {
      logger.e('Error in retryPaymentForReservation', error: e, stackTrace: s);

      if (!resultCompleter.isCompleted) {
        resultCompleter.complete(
          PaymentResult.failure(LocaleKeys.error_happened.tr()),
        );
      }

      return await resultCompleter.future;
    }
  }

  /// Ensures NearPay helper is initialized.
  ///
  /// Returns a `String` error message when initialization fails, otherwise
  /// returns `null` on success.
  Future<String?> _ensureNearpayInitialized() async {
    // If already available and initialized, nothing to do
    if (_nearpayHelper != null &&
        _nearpayHelper?.isNearpayInitialized == true) {
      return null;
    }

    // Get POS profile required by initNearPay
    final PosProfile? posProfile = await _getPosProfile();
    if (posProfile == null) {
      logger.w('POS profile not available for NearPay initialization');
      return LocaleKeys.you_dont_have_permission_to_use_this_feature.tr();
    }

    try {
      final Either<String, NearpayHelper?> result = await NearpayHelperImpl()
          .initNearPay(posProfile: posProfile);

      return result.fold(
        (String error) {
          logger.w('NearPay initialization failed: $error');
          return error;
        },
        (NearpayHelper? helper) {
          // After a successful init, NearpayHelperImpl registers itself with GetIt
          // Refresh local reference via getter
          final NearpayHelper? updated = GetIt.I.getSafe<NearpayHelper>();
          if (updated != null) {
            logger.i('NearPay initialized successfully');
          }
          return null;
        },
      );
    } catch (e, s) {
      logger.e('Error during NearPay initialization', error: e, stackTrace: s);
      return LocaleKeys.error_happened.tr();
    }
  }

  /// Binds a transaction UUID with a reservation
  Future<Either<String, String>> _bindTransactionUuidWithReservation({
    required String reservationId,
  }) async {
    try {
      // Generate a unique transaction ID
      final String transactionId =
          _nearpayHelper?.generateTransactionId() ?? const Uuid().v7();

      // Bind the transaction ID with the reservation
      return await _reservationRepository
          .bindReservationToTransaction(
            reservationId: reservationId,
            transactionId: transactionId,
            deviceId: _appServices.deviceId ?? '',
          )
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException error) => Left<String, String>(error.message),
              (void success) => Right<String, String>(transactionId),
            ),
          );
    } catch (e, s) {
      logger.e('Error binding transaction', error: e, stackTrace: s);
      return Left(LocaleKeys.error_happened.tr());
    }
  }

  /// Creates a NearPay purchase request
  Future<String?> _createNearPayPurchaseRequest({
    required BuildContext context,
    required String transactionUuid,
    required double amount,
    VoidCallback? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(PurchaseResponse response)? onSendTransactionCompleted,
    VoidCallback? onReaderDisplayed,
    VoidCallback? closeLoadingIndicator,
  }) async {
    try {
      if (_nearpayHelper == null) {
        final String errorMessage = LocaleKeys.error_happened.tr();
        onSendTransactionFailure?.call(errorMessage);
        return errorMessage;
      }

      return await _nearpayHelper!
          .createPurchase(
            amount: amount,
            transactionUuid: transactionUuid,
            onReaderFinished: () {
              closeLoadingIndicator?.call();
              onReaderFinished?.call();
            },
            onReaderWaiting: () {},
            onReaderDisplayed: () => closeLoadingIndicator?.call(),
            onSendTransactionFailure: onSendTransactionFailure,
            onSendTransactionCompleted: onSendTransactionCompleted,
            onReaderError: () {
              // logger.w('NearPay reader error occurred');
              // closeLoadingIndicator?.call();
              // onSendTransactionFailure
              //     ?.call(LocaleKeys.error_happened.tr());
            },
          )
          .then((Either<String, void> value) {
            logger.i('NearPay purchase request completed');
            // Close the loading indicator after a delay, to make sure loading sheet shows
            Future<void>.delayed(
              const Duration(seconds: 1),
              () => closeLoadingIndicator?.call(),
            );
            return value.fold(
              (String error) {
                onSendTransactionFailure?.call(error);
                return error;
              },
              (void success) => null, // null means success
            );
          });
    } catch (e, s) {
      logger.e('Error creating purchase request', error: e, stackTrace: s);
      final String errorMessage = LocaleKeys.error_happened.tr();
      onSendTransactionFailure?.call(errorMessage);
      return errorMessage;
    }
  }

  /// Gets the POS profile for the current user
  Future<PosProfile?> _getPosProfile() async {
    try {
      return await _posRepository.getPosProfile().then(
        (Either<ApiException, PosProfile> value) => value.fold(
          (ApiException error) => null,
          (PosProfile profile) => profile,
        ),
      );
    } catch (e, s) {
      logger.e('Error getting POS profile', error: e, stackTrace: s);
      return null;
    }
  }

  /// Get Owner Phone number
  ///
  Future<String?> _getOwnerPhoneNumber() async {
    try {
      final UserRepository userRepository = UserRepository(
        apiBaseHelper:
            GetIt.I.getSafe<ApiBaseHelper>() ?? ApiBaseHelper.light(Dio()),
        userId: '',
        salonId: '',
      );

      // TODO: Use the NearPay profile owner phone
      return userRepository.getFilteredUsers().then(
        (Either<ApiException, List<User>> value) =>
            value.fold((ApiException error) => null, (List<User> users) {
              if (users.isEmpty) {
                return null;
              }

              final String rawPhone = users.first.fullPhoneNumber.trim();
              if (rawPhone.isEmpty) {
                return null;
              }

              // Basic phone validation: allow optional + and 7-20 digits
              final RegExp phoneRegex = RegExp(r'^\+?\d{7,20}$');
              if (!phoneRegex.hasMatch(rawPhone)) {
                logger.w('Invalid owner phone number: $rawPhone');
                return null;
              }

              // Ensure phone number starts with '+' for international format
              return rawPhone.startsWith('+') ? rawPhone : '+$rawPhone';
            }),
      );
    } catch (e, s) {
      logger.e('Error getting owner phone number', error: e, stackTrace: s);
      return null;
    }
  }

  /// Authenticates the user with NearPay if not already authenticated
  Future<String?> _authenticateNearPayUser(
    BuildContext context,
    String phoneNumber,
  ) async {
    try {
      if (_nearpayHelper == null) {
        return LocaleKeys.error_happened.tr();
      }

      // Check if user is already authenticated
      final bool isUserAuth = _nearpayHelper!.isUserAuthenticated(phoneNumber);

      if (!isUserAuth) {
        // Authenticate with OTP
        return await _nearpayHelper!
            .authenticateWithOtp(context, mobile: phoneNumber)
            .then(
              (Either<String, NearpayUser> value) => value.fold(
                (String message) => message,
                (NearpayUser user) => null, // null means success
              ),
            );
      }

      return null; // Already authenticated
    } catch (e, s) {
      logger.e('Error authenticating NearPay user', error: e, stackTrace: s);
      return LocaleKeys.error_happened.tr();
    }
  }
}

/// Result class for payment operations
sealed class PaymentResult {
  const PaymentResult();

  /// Payment completed successfully
  const factory PaymentResult.success() = PaymentSuccess;

  /// Payment failed with error message
  const factory PaymentResult.failure(String errorMessage) = PaymentFailure;

  /// NearPay initialization failed
  const factory PaymentResult.initializationFailed(String errorMessage) =
      PaymentInitializationFailed;

  /// Check if payment was successful
  bool get isSuccess => this is PaymentSuccess;

  /// Get error message if payment failed
  String? get errorMessage => switch (this) {
    PaymentSuccess() => null,
    PaymentFailure(errorMessage: final String msg) => msg,
    PaymentInitializationFailed(errorMessage: final String msg) => msg,
  };
}

final class PaymentSuccess extends PaymentResult {
  const PaymentSuccess();
}

final class PaymentFailure extends PaymentResult {
  final String errorMessage;
  const PaymentFailure(this.errorMessage);
}

final class PaymentInitializationFailed extends PaymentResult {
  final String errorMessage;
  const PaymentInitializationFailed(this.errorMessage);
}
