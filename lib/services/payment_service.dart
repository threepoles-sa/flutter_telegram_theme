import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_terminal_sdk/models/data/transaction_response.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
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
    Function(TransactionResponse response)? onSendTransactionCompleted,
  }) async {
    try {
      // Ensure NearPay is initialized
      await _ensureNearpayInitialized();

      if (_nearpayHelper == null) {
        return LocaleKeys.you_dont_have_permission_to_use_this_feature.tr();
      }

      // Get POS profile for authentication
      final PosProfile? posProfile = await _getPosProfile();
      if (posProfile?.phoneNumber == null) {
        return LocaleKeys.you_dont_have_permission_to_use_this_feature.tr();
      }

      // 1. Authenticate user with NearPay if needed
      final String? authError = await _authenticateNearPayUser(
        context,
        posProfile!.phoneNumber!,
      );
      if (authError != null) {
        return authError;
      }

      // 2. Bind reservation ID with Transaction UUID
      final String? transactionId = await _bindTransactionUuidWithReservation(
        reservationId: reservation.id,
      );

      if (transactionId == null) {
        return LocaleKeys.error_happened.tr();
      }

      // 3. Create NearPay purchase request with loading indicators
      return await _createNearPayPurchaseRequest(
        context: context,
        transactionUuid: transactionId,
        amount: reservation.totalPriceCredit,
        onSendTransactionFailure: onSendTransactionFailure,
        onSendTransactionCompleted: onSendTransactionCompleted,
        onReaderFinished: onReaderFinished,
      );
    } catch (e, s) {
      logger.e('Error in processNearPayPayment', error: e, stackTrace: s);
      return LocaleKeys.error_happened.tr();
    }
  }

  /// Initializes NearPay system and checks readiness.
  ///
  /// Returns:
  /// - `true` if NearPay is ready to use
  /// - `false` if initialization failed or permissions are missing
  Future<bool> initializeNearPay() async {
    try {
      await _ensureNearpayInitialized();
      return _nearpayHelper != null;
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
  Future<bool> isCurrentDevicePos({
    required BuildContext context,
  }) async {
    try {
      final String? deviceId = _appServices.deviceId;
      if (deviceId == null) {
        return false;
      }

      return await _posRepository.isCurrentDevicePos(deviceId).then(
            (Either<ApiException, DeviceModel> value) => value.fold(
              (ApiException error) => false,
              (DeviceModel device) => device.isSelected,
            ),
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
  }) async {
    try {
      // Initialize NearPay first
      final bool isInitialized = await initializeNearPay();

      if (!isInitialized) {
        return PaymentResult.initializationFailed(
          LocaleKeys.you_dont_have_permission_to_use_this_feature.tr(),
        );
      }

      // Process the payment
      final String? paymentError = await processNearPayPayment(
        context: context,
        reservation: reservation,
      );

      if (paymentError == null) {
        return PaymentResult.success();
      } else {
        return PaymentResult.failure(paymentError);
      }
    } catch (e, s) {
      logger.e('Error in retryPaymentForReservation', error: e, stackTrace: s);
      return PaymentResult.failure(LocaleKeys.error_happened.tr());
    }
  }

  /// Ensures NearPay helper is initialized
  Future<void> _ensureNearpayInitialized() async {
    if (_nearpayHelper == null) {
      await NearpayHelperImpl().initNearPay();
    }
  }

  /// Binds a transaction UUID with a reservation
  Future<String?> _bindTransactionUuidWithReservation({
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
          )
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException error) => null,
              (void success) => transactionId,
            ),
          );
    } catch (e, s) {
      logger.e('Error binding transaction', error: e, stackTrace: s);
      return null;
    }
  }

  /// Creates a NearPay purchase request with loading indicators
  Future<String?> _createNearPayPurchaseRequest({
    required BuildContext context,
    required String transactionUuid,
    required double amount,
    VoidCallback? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(TransactionResponse response)? onSendTransactionCompleted,
  }) async {
    try {
      if (_nearpayHelper == null) {
        return LocaleKeys.error_happened.tr();
      }

      // Show a loading indicator while the reader is waiting, then close it
      // once the reader is displayed (so user can tap/enter PIN on device).
      Completer<void>? readerWaitingCompleter;

      try {
        // Create a new completer for this payment attempt
        readerWaitingCompleter = Completer<void>();

        // Show the loading indicator. The provided onLoading future
        // will not complete until we call completer.complete(), so
        // the sheet stays visible until the reader is displayed.
        CustomBottomSheet.showLoadingIndicator(
          context,
          message: LocaleKeys.preparing_payment_request.tr(),
          onLoading: (BuildContext sheetContext) async =>
              readerWaitingCompleter?.future ?? Future<void>.value(),
        );
      } catch (e, s) {
        logger.e(
          'Error showing reader waiting indicator',
          error: e,
          stackTrace: s,
        );
      }

      void closeLoadingIndicator() {
        try {
          if (readerWaitingCompleter != null &&
              !readerWaitingCompleter.isCompleted) {
            readerWaitingCompleter.complete();
          }
        } catch (_) {}
      }

      return await _nearpayHelper!
          .createPurchase(
        amount: amount,
        transactionUuid: transactionUuid,
        onReaderFinished: () {
          closeLoadingIndicator();
          onReaderFinished?.call();
        },
        onReaderWaiting: () {},
        onReaderDisplayed: () => closeLoadingIndicator(),
        onSendTransactionFailure: onSendTransactionFailure,
        onSendTransactionCompleted: onSendTransactionCompleted,
        onReaderError: () {
          // Optional: Handle reader error
        },
      )
          .then(
        (Either<String, void> value) {
          // Close the loading indicator after a delay, to make sure loading sheet shows
          Future<void>.delayed(
            const Duration(seconds: 1),
            () => closeLoadingIndicator(),
          );
          return value.fold(
            (String error) => error,
            (void success) => null, // null means success
          );
        },
      );
    } catch (e, s) {
      logger.e('Error creating purchase request', error: e, stackTrace: s);
      return LocaleKeys.error_happened.tr();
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
            .authenticateWithOtp(
              context,
              mobile: phoneNumber,
            )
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
