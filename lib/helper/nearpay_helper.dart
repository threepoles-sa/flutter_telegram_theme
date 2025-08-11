import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_terminal_sdk/flutter_terminal_sdk.dart';
import 'package:flutter_terminal_sdk/models/card_reader_callbacks.dart';
import 'package:flutter_terminal_sdk/models/data/transaction_response.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:flutter_terminal_sdk/models/purchase_callbacks.dart';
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
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:uuid/uuid.dart';

/// Interface for NearPay SDK operations.
/// Provides methods for initializing the SDK, authenticating users, managing terminals, and creating purchases.
abstract class NearpayHelper {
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

  /// Get terminal for the user
  ///
  /// [userUUID] - The UUID of the user to fetch terminals for.
  ///
  /// Returns either an error message or a TerminalConnectionModel object.
  Future<Either<String, TerminalConnectionModel>> getTerminals(String userUUID);

  /// Create a purchase using the connected terminal
  ///
  /// [amount] - The amount for the purchase in the smallest currency unit.
  /// [customerReferenceNumber] - An optional reference number for the customer.
  Future<void> createPurchase({
    required int amount,
    String? customerReferenceNumber,
  });

  /// Connect to a terminal
  ///
  /// Returns either an error message or a TerminalConnectionModel object.
  Future<Either<String, TerminalConnectionModel>> connectTerminal();

  /// Get the connected terminal
  TerminalConnectionModel? get connectedTerminal;

  /// Set the connected terminal
  ///
  /// [terminal] - The terminal to set as connected.
  void setConnectedTerminal(TerminalConnectionModel? terminal);
}

/// Implementation of the NearpayHelper interface.
/// Handles the integration with the NearPay SDK and provides concrete implementations for the defined methods.
class NearpayHelperImpl implements NearpayHelper {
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
  /// Sends an OTP to the provided mobile number and verifies it.
  @override
  Future<Either<String, NearpayUser>> authenticateWithOtp(
    BuildContext context, {
    required String mobile,
  }) async {
    NearpayUser? user;

    // Step 1: Check if the current user has a UUID
    // If the user has a UUID, fetch the user details
    // If the user does not have a UUID, send an OTP to the provided mobile number
    try {
      final AppServices? appServices = GetIt.I.getSafe<AppServices>();
      AuthSettings? authSettings = appServices?.authSettings;
      logger.i('Auth settings: ${authSettings?.nearpayUuid}');

      if (authSettings != null && authSettings.nearpayUuid.isNotBlank) {
        user = await _terminalSdk.getUserByUUID(
          uuid: authSettings.nearpayUuid ?? '',
        );
        logger.i('User fetched by UUID: $user');
        return Right<String, NearpayUser>(user);
      }
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e('Error fetching user by UUID', error: e, stackTrace: s);
    }

    context.showWarningSnackBar(message: 'User Not Found & is terminal initialized: ${_terminalSdk.isInitialized}');

    logger.i('_terminalSdk: ${_terminalSdk.isInitialized}');

    // return Left<String, NearpayUser>(LocaleKeys.error_happened.tr());

    // Step 2: Send OTP to the provided mobile number
    try {
      await _terminalSdk.sendMobileOtp(mobile);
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

    // Step 3: Show OTP authentication bottom sheet
    await CustomBottomSheet.showOtpAuthentication(
      context,
      onConfirm: (String otp) async {
        try {
          user = await _terminalSdk.verifyMobileOtp(
            mobileNumber: mobile,
            code: otp,
          );

          final AppServices? appServices = GetIt.I.getSafe<AppServices>();
          AuthSettings? authSettings = appServices?.authSettings;


          if (authSettings != null && user != null) {
            authSettings = authSettings.copyWith(
              nearpayUuid: user?.userUUID ?? '',
            );
          logger.i('Auth settings: ${authSettings?.nearpayUuid}');

            await appServices?.updateAuthSettings(authSettings);
          }
          logger.i('User authenticated successfully. UUID: ${user?.userUUID}');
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

    // Step 4: Return the result
    return user == null
        ? Left<String, NearpayUser>(LocaleKeys.error_happened.tr())
        : Right<String, NearpayUser>(user!);
  }

  /// Fetch the list of terminals for the given user UUID.
  @override
  Future<Either<String, TerminalConnectionModel>> getTerminals(
    String userUUID,
  ) async {
    try {
      final List<TerminalConnectionModel> fetchedTerminals =
          await _terminalSdk.getTerminalList(
        userUUID,
        page: 1,
        pageSize: 10,
      );
      logger.i('Fetched terminals: $fetchedTerminals');

      if (fetchedTerminals.isEmpty) {
        logger.w('No terminals found for user: $userUUID');
      } else {
        setConnectedTerminal(fetchedTerminals.first);
        logger.i('Connected terminal: ${connectedTerminal}');
      }

      return fetchedTerminals.isEmpty
          ? Left<String, TerminalConnectionModel>(
              LocaleKeys.you_cant_use_this_tool.tr(),
            )
          : Right<String, TerminalConnectionModel>(fetchedTerminals.first);
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e('Error getting terminals', error: e, stackTrace: s);
      return Left<String, TerminalConnectionModel>(
        LocaleKeys.error_happened.tr(),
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

  /// Connect to the first available terminal.
  @override
  Future<Either<String, TerminalConnectionModel>> connectTerminal() async {
    try {
      // Retrieve the first terminal connection from the list of fetched terminals.
      final TerminalConnectionModel? firstTerminal = _connectedTerminal;

      if (firstTerminal == null) {
        logger.w('No terminal available to connect.');
        return Left<String, TerminalConnectionModel>(
          LocaleKeys.error_happened.tr(),
        );
      }

      // Connect to the terminal using the SDK.
      final TerminalModel connectedTerminal =
          await _terminalSdk.connectTerminal(
        tid: firstTerminal.tid,
        userUUID: firstTerminal.userUUID,
        terminalUUID: firstTerminal.uuid,
      );

      // Update the connected terminal model.
      setTerminalModel = connectedTerminal;

      logger.i('Connected to terminal: ${connectedTerminal.terminalUUID}');
      return Right<String, TerminalConnectionModel>(firstTerminal);
    } catch (e, s) {
      await Sentry.captureException(
        e,
        stackTrace: s,
      );
      logger.e('Error connecting terminal: $e');
      return Left<String, TerminalConnectionModel>(
        LocaleKeys.error_happened.tr(),
      );
    }
  }
}
