import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_terminal_sdk/flutter_terminal_sdk.dart';
import 'package:flutter_terminal_sdk/models/PermissionStatus.dart';
import 'package:flutter_terminal_sdk/models/card_reader_callbacks.dart';
import 'package:flutter_terminal_sdk/models/data/transaction_response.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:flutter_terminal_sdk/models/purchase_callbacks.dart';
import 'package:flutter_terminal_sdk/models/send_otp_response.dart';
import 'package:flutter_terminal_sdk/models/terminal_connection_response.dart';
import 'package:flutter_terminal_sdk/models/terminal_response.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:uuid/uuid.dart';

/// Interface for NearPay SDK operations.
/// Provides methods for initializing the SDK, authenticating users, managing terminals, and creating purchases.
abstract class NearpayHelper {
  NearpayUser? currentUser;

  /// Initialize NearPay SDK
  Future<void> initNearPay();

  /// Authenticate user with OTP
  ///
  /// [context] - The BuildContext for showing UI elements.
  /// [mobile] - The mobile number to send the OTP to.
  ///
  /// Returns either an error message or a NearpayUser object.
  Future<Either<String, NearpayUser>> authenticateWithOtp(
    BuildContext context, {
    required String mobile,
  });

  // /// Get terminal for the user
  // ///
  // /// [userUUID] - The UUID of the user to fetch terminals for.
  // ///
  // /// Returns either an error message or a TerminalConnectionModel object.
  // Future<Either<String, TerminalConnectionModel>> getTerminals(String userUUID);

  /// Create a purchase using the connected terminal
  ///
  /// [amount] - The amount for the purchase in the smallest currency unit.
  /// [customerReferenceNumber] - An optional reference number for the customer.
  Future<void> createPurchase({
    required int amount,
    String? customerReferenceNumber,
  });

  /// Connect to a terminal
  /// [userUUID] - The UUID of the user to connect the terminal to.
  /// [context] - The BuildContext for showing UI elements.
  ///
  /// Returns either an error message or a TerminalModel object.
  ///
  Future<Either<String, TerminalModel>> connectTerminal({
    required String userUUID,
    BuildContext? context,
  });

  /// Get the connected terminal
  TerminalConnectionModel? get connectedTerminal;

  /// Set the connected terminal
  ///
  /// [terminal] - The terminal to set as connected.
  void setConnectedTerminal(TerminalConnectionModel? terminal);

  /// Is current device supported for NearPay?
  Future<bool> isDeviceSupported();

  /// Logout the current user and clean up resources.
  Future<void> logout();
}

/// Implementation of the NearpayHelper interface.
/// Handles the integration with the NearPay SDK and provides concrete implementations for the defined methods.
class NearpayHelperImpl implements NearpayHelper {
  @override
  NearpayUser? currentUser;

  static final FlutterTerminalSdk _terminalSdk = FlutterTerminalSdk();
  static TerminalConnectionModel? _connectedTerminal;
  static TerminalModel? _terminalModel;

  /// Get the currently connected terminal.
  @override
  TerminalConnectionModel? get connectedTerminal => _connectedTerminal;

  /// Set the currently connected terminal.
  @override
  void setConnectedTerminal(TerminalConnectionModel? terminal) {
    _connectedTerminal = terminal;
  }

  /// Get the terminal model.
  TerminalModel? get terminalModel => _terminalModel;

  /// Set the terminal model.
  set setTerminalModel(TerminalModel? model) {
    _terminalModel = model;
  }

  /// Initialize the NearPay SDK with the required configurations.
  @override
  Future<void> initNearPay() async {
    try {
      await _terminalSdk.initialize(
        environment: Environment.sandbox,
        googleCloudProjectNumber: Env.googleCloudProjectNumber,
        huaweiSafetyDetectApiKey: 'your_api_key',
        country: Country.sa,
      );

      if (GetIt.I.isRegistered<NearpayHelper>()) {
        GetIt.I.unregister<NearpayHelper>();
      }

      GetIt.I.registerSingleton<NearpayHelper>(this);
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e(
        'Error initializing terminal SDK',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// Authenticate the user using OTP.
  ///
  /// This method sends an OTP to the provided mobile number and verifies it.
  /// If the user has a UUID, it fetches the user details and connects to a terminal.
  /// If the user does not have a UUID, it sends an OTP and verifies it.
  ///
  /// [context] - The BuildContext for showing UI elements.
  /// [mobile] - The mobile number to send the OTP to.
  ///
  /// Returns either an error message or a NearpayUser object.
  @override
  Future<Either<String, NearpayUser>> authenticateWithOtp(
    BuildContext context, {
    required String mobile,
  }) async {
    NearpayUser? user;

    // Check if the current user is already authenticated with the same mobile number.
    if (currentUser != null && currentUser?.mobile == mobile) {
      user = currentUser;
    }

    // Step 1: Fetch user details using UUID if available.
    try {
      final AppServices? appServices = GetIt.I.getSafe<AppServices>();
      AuthSettings? authSettings = appServices?.authSettings;
      logger.i('Auth settings: ${authSettings?.nearpayUuid}');

      if (authSettings != null &&
          authSettings.nearpayUuid.containsKey(mobile)) {
        final String? uuid = authSettings.nearpayUuid[mobile];

        if (uuid != null) {
          currentUser = user = await _terminalSdk.getUserByUUID(
            uuid: uuid,
          );

          logger.i('User fetched by UUID: $user');
        } else {
          logger.e('UUID not found for mobile: $mobile');
        }
      }
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e('Error fetching user by UUID', error: e, stackTrace: s);
    }

    // Step 2: Send OTP to the provided mobile number if user is not found.
    if (user == null) {
      try {
        await _terminalSdk.sendMobileOtp(mobile).then(
              (OtpResponse value) {},
            );
      } catch (e, s) {
        await Sentry.captureException(
          e,
          stackTrace: s,
        );
        logger.e('Error sending OTP', error: e, stackTrace: s);
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_happened.tr(),
        );
        return Left(LocaleKeys.error_happened.tr());
      }

      // Step 3: Show OTP authentication bottom sheet for user verification.
      await CustomBottomSheet.showOtpAuthentication(
        context,
        onConfirm: (String otp) async {
          try {
            logger.i('Verifying OTP: $otp for mobile: $mobile');

            currentUser = user = await _terminalSdk.verifyMobileOtp(
              mobileNumber: mobile,
              code: otp,
            );

            final AppServices? appServices = GetIt.I.getSafe<AppServices>();
            AuthSettings? authSettings = appServices?.authSettings;

            if (authSettings != null && user != null) {
              authSettings = authSettings.copyWith(
                nearpayUuid: <String, String>{
                  ...authSettings.nearpayUuid,
                  mobile: user?.userUUID ?? '',
                },
              );

              logger.i('Auth settings: ${authSettings.nearpayUuid}');

              await appServices?.updateAuthSettings(authSettings);
            }
            logger
                .i('User authenticated successfully. UUID: ${user?.userUUID}');
          } catch (e, s) {
            context.showErrorSnackBar(
              message: e.toString(),
            );
            await Sentry.captureException(
              e,
              stackTrace: s,
            );
            logger.e('Error verifying OTP', error: e, stackTrace: s);
          }
        },
      );
    }

    // Step 4: If user is null, return an error message
    // And connect to a terminal for the authenticated user.
    if (user == null) {
      return Left<String, NearpayUser>(LocaleKeys.error_happened.tr());
    } else {
      // Step 5: Connect to a terminal for the authenticated user.
      final Either<String, TerminalModel> result = await connectTerminal(
        context: context.mounted ? context : null,
        userUUID: user?.userUUID ?? '',
      );

      return result.fold(
        (String error) {
          logger.e('Error connecting terminal: $error');
          return Left<String, NearpayUser>(error);
        },
        (TerminalModel terminal) {
          logger.i('Connected to terminal: ${terminal.tid}');
          return Right<String, NearpayUser>(user!);
        },
      );
    }
  }

  /// Create a purchase using the connected terminal.
  @override
  Future<void> createPurchase({
    required int amount,
    String? customerReferenceNumber,
  }) async {
    try {
      final String transactionUuid =
          const Uuid().v4(); // Unique transaction UUID

      await _terminalModel?.purchase(
        amount: amount,
        scheme: null, // Accept all schemes if null
        customerReferenceNumber: customerReferenceNumber ?? '',
        transactionUuid: transactionUuid,
        callbacks: PurchaseCallbacks(
          cardReaderCallbacks: CardReaderCallbacks(
            onReadingStarted: () => logger.i('Reading started...'),
            onReaderDisplayed: () => logger.i('Reader displayed'),
            onReaderClosed: () => logger.i('Reader closed'),
            onReaderWaiting: () => logger.i('Reader waiting...'),
            onReaderReading: () => logger.i('Reader reading...'),
            onReaderRetry: () => logger.i('Reader retrying...'),
            onPinEntering: () => logger.i('Entering PIN...'),
            onReaderFinished: () => logger.i('Reader finished.'),
            onReaderError: (String message) =>
                logger.e('Reader error: $message'),
            onCardReadSuccess: () => logger.i('Card read successfully.'),
            onCardReadFailure: (String message) =>
                logger.e('Card read failure: $message'),
          ),
          onSendTransactionFailure: (String message) =>
              logger.e('Transaction failed: $message'),
          onSendTransactionCompleted:
              (TransactionResponse transactionResponse) {
            logger.i(
              'Transaction success: ID=${transactionResponse.id}, Amount=${transactionResponse.amountOther}',
            );
            // Handle receipt based on country
            // transactionResponse.events?[0].receipt?.getMadaReceipt() for Saudi Arabia
            // transactionResponse.events?[0].receipt?.getEPXReceipt() for USA
            // transactionResponse.events?[0].receipt?.getBKMReceipt() for Turkey
          },
        ),
      );
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e('Error purchasing: $e');
    }
  }

  Future<TerminalConnectionModel> _getTerminalForUser(
    String userUUID,
  ) async {
    try {
      final List<TerminalConnectionModel> terminals =
          await _terminalSdk.getTerminalList(userUUID);

      if (terminals.isEmpty) {
        throw Exception(LocaleKeys.no_terminals_available.tr());
      }

      // Find the first available terminal that is not busy or locked
      final TerminalConnectionModel? terminal = terminals.firstWhereOrNull(
        (TerminalConnectionModel element) {
          logger.i(
            'Checking terminal: ${element.tid}, \nbusy: ${element.busy}, \nlocked: ${element.isLocked}',
          );
          return true;
        },
      );

      if (terminal == null) {
        throw Exception(LocaleKeys.no_terminals_available.tr());
      } else {
        setConnectedTerminal(terminal);
      }

      return terminal;
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error fetching terminals: $e', error: e, stackTrace: s);
      throw e;
    }
  }

  @override
  Future<Either<String, TerminalModel>> connectTerminal({
    required String userUUID,
    BuildContext? context,
  }) async {
    final bool showLoading = context != null;

    if (terminalModel?.isReady == true) {
      // If the terminal is already connected and ready, return it immediately.
      return Right<String, TerminalModel>(terminalModel!);
    }

    try {
      TerminalConnectionModel? terminal;

      // if (showLoading) {
      //   // Show loading indicator and execute terminal connection
      //   await CustomBottomSheet.showLoadingIndicator(
      //     context,
      //     onLoading: (BuildContext context) async {
      //       terminal = await _getTerminalForUser(userUUID);
      //     },
      //     message: LocaleKeys.connecting_to_terminal.tr(),
      //   );
      // } else {
      terminal = await _getTerminalForUser(userUUID);
      // }

      if (terminal != null) {
        final TerminalModel? connectedTerminal =
            await terminal?.connect(_terminalSdk);
        setTerminalModel = connectedTerminal;

        return Right<String, TerminalModel>(connectedTerminal!);
      } else {
        return Left<String, TerminalModel>(
          LocaleKeys.no_terminals_available.tr(),
        );
      }
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error connecting terminal: $e', error: e, stackTrace: s);
      return Left<String, TerminalModel>(
        e.toString().contains(LocaleKeys.no_terminals_available.tr())
            ? LocaleKeys.no_terminals_available.tr()
            : LocaleKeys.error_connecting_terminal.tr(),
      );
    }
  }

  @override
  Future<bool> isDeviceSupported() async {
    try {
      bool hasNFC = false;
      List<PermissionStatus> supportedPermissions = <PermissionStatus>[];

      await Future.wait(<Future<void>>[
        _terminalSdk.checkRequiredPermissions().then(
              (List<PermissionStatus> permissions) =>
                  supportedPermissions = permissions,
            ),
        _terminalSdk
            .isNfcEnabled()
            .then((bool isSupported) => hasNFC = isSupported),
      ]);

      logger.i(
        'Device NFC support: $hasNFC, Permissions: $supportedPermissions',
      );

      supportedPermissions.every((PermissionStatus status) {
        logger
            .i('Permission status: ${status.permission} - ${status.isGranted}');
        return status.isGranted ?? false;
      });

      return hasNFC && supportedPermissions.isEmpty;
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error checking device support: $e', error: e, stackTrace: s);
      return false;
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Clear the current user and connected terminal.
      final String? userUUID = currentUser?.userUUID;
      currentUser = null;
      setConnectedTerminal(null);

      // Perform any additional cleanup if required by the SDK.
      if (userUUID != null) {
        await _terminalSdk.logout(uuid: userUUID);
      }

      logger.i('User logged out successfully.');
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error during logout: $e', error: e, stackTrace: s);
    }
  }
}
