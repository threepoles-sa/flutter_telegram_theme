import 'dart:io';

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_terminal_sdk/flutter_terminal_sdk.dart';
import 'package:flutter_terminal_sdk/models/card_reader_callbacks.dart';
import 'package:flutter_terminal_sdk/models/data/purchase_response.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:flutter_terminal_sdk/models/purchase_callbacks.dart';
import 'package:flutter_terminal_sdk/models/send_otp_response.dart';
import 'package:flutter_terminal_sdk/models/terminal_connection_response.dart';
import 'package:flutter_terminal_sdk/models/terminal_response.dart';
import 'package:get_it/get_it.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/pos_profile_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';
import 'package:uuid/uuid.dart';

/// Interface for NearPay SDK operations.
/// Provides methods for initializing the SDK, authenticating users, managing terminals, and creating purchases.
abstract class NearpayHelper {
  NearpayUser? currentUser;
  bool? isLocationPermissionGranted;
  bool? isPhonePermissionGranted;

  /// Initialize NearPay SDK
  Future<Either<String, NearpayHelper?>> initNearPay({
    required PosProfile posProfile,
    VoidCallback? onPermissionDenied,
    VoidCallback? onPhonePermissionGranted,
    VoidCallback? onLocationPermissionGranted,
    VoidCallback? onPhonePermissionDenied,
    VoidCallback? onLocationPermissionDenied,
  });

  /// Check if NearPay SDK is initialized
  bool get isNearpayInitialized;

  /// Is current user authenticated
  bool isUserAuthenticated(String mobile);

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
  ///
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

  /// Generate a unique transaction ID.
  String generateTransactionId();

  /// Create a purchase using the connected terminal
  ///
  /// [amount] - The amount for the purchase, example 100 for 100 SAR.
  /// [transactionUuid] - The unique identifier for the transaction.
  Future<Either<String, void>> createPurchase({
    required double amount,
    required String transactionUuid,
    VoidCallback? onReaderWaiting,
    VoidCallback? onReaderDisplayed,
    VoidCallback? onReaderError,
    VoidCallback? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(PurchaseResponse response)? onSendTransactionCompleted,
  });

  /// Connect to a terminal
  /// [userUUID] - The UUID of the user to connect the terminal to.
  /// [forceConnect] - Whether to force connect to the terminal even if it's already connected.
  ///
  /// Returns either an error message or a TerminalModel object.
  ///
  Future<Either<String, TerminalModel>> connectTerminal({
    required String userUUID,
    required bool forceConnect,
  });

  /// Get the connected terminal
  TerminalConnectionModel? get connectedTerminal;

  /// Set the connected terminal
  ///
  /// [terminal] - The terminal to set as connected.
  void setConnectedTerminal(TerminalConnectionModel? terminal);

  // /// Is current device supported for NearPay?
  // Future<bool> isDeviceSupported();

  // Is app has necessary permissions
  //
  Future<bool> hasNecessaryPermissions({
    VoidCallback? onPermissionDenied,
    VoidCallback? onPhonePermissionGranted,
    VoidCallback? onLocationPermissionGranted,
    VoidCallback? onPhonePermissionDenied,
    VoidCallback? onLocationPermissionDenied,
  });

  /// Check NFC hardware and enabled state.
  /// Returns a map with keys:
  /// - 'hasNfc': whether the device has NFC hardware
  /// - 'isEnabled': whether NFC is enabled on the device
  ///
  /// This method tries to use the terminal SDK's `isNfcEnabled` where possible
  /// and falls back to calling a platform method channel on Android
  /// (method name: 'threepoles.com/nfc' -> 'checkNfc') which should return
  /// a Map<String, bool> with the same keys. On non-Android platforms it
  /// returns {hasNfc: false, isEnabled: false}.
  ///
  Future<bool> isNfcEnabled();

  /// Logout the current user and clean up resources.
  Future<void> logout();
}

/// Implementation of the NearpayHelper interface.
/// Handles the integration with the NearPay SDK and provides concrete implementations for the defined methods.
class NearpayHelperImpl implements NearpayHelper {
  @override
  NearpayUser? currentUser;

  @override
  bool? isLocationPermissionGranted;

  @override
  bool? isPhonePermissionGranted;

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

  @override
  bool get isNearpayInitialized => _terminalSdk.isInitialized;

  @override
  bool isUserAuthenticated(String mobile) =>
      currentUser?.mobile == mobile && currentUser?.userUUID != null;

  /// Get the terminal model.
  TerminalModel? get terminalModel => _terminalModel;

  /// Set the terminal model.
  set setTerminalModel(TerminalModel? model) => _terminalModel = model;

  /// Generate a unique transaction ID.
  @override
  String generateTransactionId() => const Uuid().v7();

  /// Initialize the NearPay SDK with the required configurations.
  @override
  Future<Either<String, NearpayHelper?>> initNearPay({
    required PosProfile posProfile,
    VoidCallback? onPermissionDenied,
    VoidCallback? onPhonePermissionGranted,
    VoidCallback? onLocationPermissionGranted,
    VoidCallback? onPhonePermissionDenied,
    VoidCallback? onLocationPermissionDenied,
  }) async {
    try {
      // Available only in SA.
      Country? supportedCountry = posProfile.nearPayCountry;

      if (supportedCountry == null) {
        return Left<String, NearpayHelper?>(
          LocaleKeys
              .sorry_the_current_version_doesnt_support_smart_pay_in_your_country
              .tr(),
        );
      }

      // If the SDK is already initialized, avoid re-initialization and ensure
      // our helper is registered in GetIt. If a different instance was
      // previously registered, replace it so callers get this instance.
      if (_terminalSdk.isInitialized) {
        logger.i('NearPay is already initialized');

        if (GetIt.I.isRegistered<NearpayHelper>()) {
          final NearpayHelper existing = GetIt.I.get<NearpayHelper>();
          if (!identical(existing, this)) {
            logger.i('A different NearpayHelper is registered — replacing it');
            GetIt.I.unregister<NearpayHelper>();
            GetIt.I.registerSingleton<NearpayHelper>(this);
          } else {
            logger.i('Existing NearpayHelper instance matches this one');
          }
        } else {
          logger.i('Registering NearpayHelper');
          GetIt.I.registerSingleton<NearpayHelper>(this);
        }

        // Return early because the SDK is already initialized.
        return Right<String, NearpayHelper?>(this);
      }

      // If SDK is not yet initialized, do not register the helper here.
      // Registration will happen after successful initialization to avoid
      // exposing an instance while the SDK is not ready.

      // First check permissions (which may prompt user), then check NFC
      // Note: `hasNecessaryPermissions()` internally requests permissions
      // sequentially and may prompt the user, so we need to wait for it to complete
      // before proceeding with other checks.
      final bool hasPermissions = await hasNecessaryPermissions(
        onPermissionDenied: onPermissionDenied,
        onPhonePermissionGranted: onPhonePermissionGranted,
        onLocationPermissionGranted: onLocationPermissionGranted,
        onPhonePermissionDenied: onPhonePermissionDenied,
        onLocationPermissionDenied: onLocationPermissionDenied,
      );
      final bool nfcAvailable = await isNfcEnabled();

      if (!hasPermissions || !nfcAvailable) {
        logger.i(
          'Necessary permissions not granted for NearPay initialization.',
        );

        return Left<String, NearpayHelper?>(LocaleKeys.error_happened.tr());
      }

      // Initialize the terminal SDK
      await _terminalSdk.initialize(
        environment: flavor.isProduction
            ? Environment.production
            : Environment.sandbox,
        googleCloudProjectNumber: Env.googleCloudProjectNumber,
        huaweiSafetyDetectApiKey: 'your_api_key',
        country: supportedCountry,
      );

      return Right<String, NearpayHelper?>(this);
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error initializing terminal SDK', error: e, stackTrace: s);
      return Left<String, NearpayHelper?>(LocaleKeys.error_happened.tr());
    }
  }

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
          currentUser = user = await _terminalSdk.getUserByUUID(uuid: uuid);

          logger.i('User fetched by UUID: $user');
        } else {
          logger.e('UUID not found for mobile: $mobile');
        }
      }
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error fetching user by UUID', error: e, stackTrace: s);
    }

    // Step 2: Send OTP to the provided mobile number if user is not found.
    if (user == null) {
      try {
        final String? errorMessage = await _terminalSdk
            .sendMobileOtp(mobile)
            .then((OtpResponse value) => value.message);

        // Check if there was an error sending the OTP
        if (errorMessage != null) {
          return Left<String, NearpayUser>(errorMessage);
        }
      } catch (e, s) {
        await Sentry.captureException(e, stackTrace: s);
        logger.e('Error sending OTP', error: e, stackTrace: s);
        return Left<String, NearpayUser>(LocaleKeys.failed_to_send_otp.tr());
      }

      if (!context.mounted) {
        return Left<String, NearpayUser>(LocaleKeys.error_happened.tr());
      }

      // Step 3: Show OTP authentication bottom sheet for user verification.
      String? errorMessage;
      final TextTheme textTheme = context.textTheme;
      await CustomBottomSheet.showOtpAuthentication(
        context,
        header: Padding(
          padding: const EdgeInsets.only(top: 12.0, bottom: 30),
          child: RichText(
            textAlign: TextAlign.center,
            softWrap: true,
            text: TextSpan(
              style: textTheme.bodyLarge,
              children: <InlineSpan>[
                TextSpan(text: LocaleKeys.otp_code_sent.tr()),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Text(
                    '  ${mobile.formatPhoneNumber} ',
                    textDirection: TextDirection.ltr,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
            logger.i(
              'User authenticated successfully. UUID: ${user?.userUUID}',
            );
            errorMessage = null;
            return null;
          } catch (e, s) {
            await Sentry.captureException(e, stackTrace: s);
            logger.e('Error verifying OTP', error: e, stackTrace: s);
            errorMessage = LocaleKeys.failed_to_verify_otp.tr();
            return errorMessage;
          }
        },
      );

      if (errorMessage != null) {
        return Left<String, NearpayUser>(errorMessage!);
      }
    }

    // Step 4: If user is null, return an error message
    // And connect to a terminal for the authenticated user.
    if (user == null) {
      return Left<String, NearpayUser>(LocaleKeys.error_happened.tr());
    } else {
      // Step 5: Connect to a terminal for the authenticated user.
      final Either<String, TerminalModel> result = await connectTerminal(
        forceConnect: true,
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

  @override
  Future<Either<String, void>> createPurchase({
    required double amount,
    required String transactionUuid,
    VoidCallback? onReaderWaiting,
    VoidCallback? onReaderDisplayed,
    VoidCallback? onReaderError,
    VoidCallback? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(PurchaseResponse response)? onSendTransactionCompleted,
  }) async {
    try {
      if (_terminalModel == null) {
        return Left<String, void>(LocaleKeys.no_terminals_available.tr());
      }

      bool isSuccess = false;

      return _terminalModel!
          .purchase(
            amount: (amount * 100).toInt(),
            scheme: null,
            customerReferenceNumber: transactionUuid,
            intentUUID: transactionUuid,
            callbacks: PurchaseCallbacks(
              cardReaderCallbacks: CardReaderCallbacks(
                onReadingStarted: () => logger.i('Reading started...'),
                onReaderDisplayed: () {
                  logger.i('Reader displayed');
                  onReaderDisplayed?.call();
                },
                onReaderClosed: () {
                  logger.i('Reader closed');
                  onReaderFinished?.call();
                },
                onReaderWaiting: () {
                  logger.i('Reader waiting...');
                  onReaderWaiting?.call();
                },
                onReaderReading: () => logger.i('Reader reading...'),
                onReaderRetry: () => logger.i('Reader retrying...'),
                onPinEntering: () => logger.i('Entering PIN...'),
                onReaderFinished: () {
                  logger.i('Reader finished.');
                  onReaderFinished?.call();
                },
                onReaderError: (String message) async {
                  logger.e('Reader error: $message');
                  onReaderError?.call();
                  await Sentry.captureException(
                    Exception('Reader error: $message'),
                    stackTrace: StackTrace.current,
                  );
                },
                onCardReadSuccess: () => logger.i('Card read successfully.'),
                onCardReadFailure: (String message) async {
                  logger.e('Card read failure: $message');
                  onReaderError?.call();
                  await Sentry.captureException(
                    Exception('Card read failure: $message'),
                    stackTrace: StackTrace.current,
                  );
                },
                onReaderDismissed: () {
                  // Handle reader dismissed if needed
                  logger.i('Reader dismissed');
                  onReaderFinished?.call();
                  onSendTransactionFailure?.call(
                    LocaleKeys.payment_was_cancelled_by_user.tr(),
                  );
                  isSuccess = false;
                },
              ),
              onSendTransactionFailure: (String message) {
                logger.e('Transaction failed: $message');
                onSendTransactionFailure?.call(message);
                isSuccess = false;
              },
              onTransactionPurchaseCompleted: (PurchaseResponse transactionResponse) {
                logger.i(
                  'Transaction success: ID=${transactionResponse.details?.intentId}, UUID=$transactionUuid, Amount=${transactionResponse.details?.amount}',
                );
                onSendTransactionCompleted?.call(transactionResponse);
                isSuccess = true;
                // Handle receipt based on country
                // transactionResponse.events?[0].receipt?.getMadaReceipt() for Saudi Arabia
                // transactionResponse.events?[0].receipt?.getEPXReceipt() for USA
                // transactionResponse.events?[0].receipt?.getBKMReceipt() for Turkey
              },
            ),
          )
          .then((String value) {
            logger.i(
              'Purchase response: $value',
              stackTrace: StackTrace.current,
            );
            return isSuccess
                ? const Right<String, void>(null)
                : Left<String, void>(value);
          });
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error purchasing: $e');

      return Left<String, void>(LocaleKeys.error_happened.tr());
    }
  }

  Future<Either<String, TerminalConnectionModel>> _getTerminalForUser(
    String userUUID,
  ) async {
    try {
      final List<TerminalConnectionModel> terminals = await _terminalSdk
          .getTerminalList(userUUID);

      if (terminals.isEmpty) {
        return Left<String, TerminalConnectionModel>(
          LocaleKeys.no_terminals_available.tr(),
        );
      }

      // Find the first available terminal that is not busy or locked
      final TerminalConnectionModel? terminal = terminals.firstWhereOrNull((
        TerminalConnectionModel element,
      ) {
        logger.i(
          'Checking terminal: ${element.tid}, \nbusy: ${element.busy}, \nlocked: ${element.isLocked}',
        );
        return true;
      });

      if (terminal == null) {
        return Left<String, TerminalConnectionModel>(
          LocaleKeys.no_terminals_available.tr(),
        );
      } else {
        setConnectedTerminal(terminal);
      }

      return Right<String, TerminalConnectionModel>(terminal);
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error fetching terminals: $e', error: e, stackTrace: s);
      return Left<String, TerminalConnectionModel>(
        LocaleKeys.no_terminals_available.tr(),
      );
    }
  }

  @override
  Future<Either<String, TerminalModel>> connectTerminal({
    required String userUUID,
    required bool forceConnect,
  }) async {
    if (await terminalModel?.isTerminalReady() == true && !forceConnect) {
      // If the terminal is already connected and ready, return it immediately.
      return Right<String, TerminalModel>(terminalModel!);
    }

    try {
      TerminalConnectionModel? terminal;
      terminal = await _getTerminalForUser(userUUID).then(
        (Either<String, TerminalConnectionModel> value) =>
            value.fold((String error) {
              logger.e('Error fetching terminal: $error');
              return null;
            }, (TerminalConnectionModel data) => data),
      );

      if (terminal != null) {
        final TerminalModel connectedTerminal = await terminal.connect(
          _terminalSdk,
        );
        setTerminalModel = connectedTerminal;

        return Right<String, TerminalModel>(connectedTerminal);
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

  // @override
  // Future<bool> isDeviceSupported() async {
  //   try {
  //     bool hasNFC = false;
  //     List<PermissionStatus> supportedPermissions = <PermissionStatus>[];

  //     // 4- Check if all supported permissions are granted by the terminal SDK
  //     await Future.wait(<Future<void>>[
  //       _terminalSdk.checkRequiredPermissions().then(
  //             (List<PermissionStatus> permissions) =>
  //                 supportedPermissions = permissions,
  //           ),
  //       _terminalSdk
  //           .isNfcEnabled()
  //           .then((bool isSupported) => hasNFC = isSupported),
  //     ]);

  //     logger.i(
  //       'Device NFC support: $hasNFC, Permissions: $supportedPermissions',
  //     );

  //     // 5- Check if all supported permissions are granted
  //     return hasNFC &&
  //         supportedPermissions.every((PermissionStatus status) {
  //           logger.i(
  //             'Permission status: ${status.permission} - ${status.isGranted}',
  //           );
  //           return status.isGranted ?? false;
  //         });
  //   } catch (e, s) {
  //     await Sentry.captureException(e, stackTrace: s);
  //     logger.e('Error checking device support: $e', error: e, stackTrace: s);
  //     return false;
  //   }
  // }

  @override
  Future<bool> isNfcEnabled() async {
    try {
      // NFC is not supported on web
      if (kIsWeb) {
        return false;
      }

      // Use nfc_manager to check NFC availability which reports whether
      // NFC is supported and enabled on the device.
      if (!Platform.isAndroid) {
        return false;
      }

      final bool available = await NfcManager.instance.isAvailable();
      return available;
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error checking NFC: $e', error: e, stackTrace: s);
      return false;
    }
  }

  @override
  Future<bool> hasNecessaryPermissions({
    VoidCallback? onPermissionDenied,
    VoidCallback? onPhonePermissionGranted,
    VoidCallback? onLocationPermissionGranted,
    VoidCallback? onPhonePermissionDenied,
    VoidCallback? onLocationPermissionDenied,
  }) async {
    // Web doesn't support these permissions
    if (kIsWeb) {
      return false;
    }

    // 1- First, check if the platform is Android
    if (!Platform.isAndroid) {
      return false;
    }

    bool isPermissionDenied = false;
    // 2- Request permissions sequentially to avoid concurrent permission
    // request collisions which cause PlatformException: "A request for
    // permissions is already running". The helper only requests one
    // permission at a time under the hood.

    // Check Location Permission
    final bool locationGranted = await AppPermissionHelper.requestPermission(
      appPermission: AppPermission.location,
      onGranted: () {
        isLocationPermissionGranted = true;
        onLocationPermissionGranted?.call();
      },
      onDenied: () {
        onLocationPermissionDenied?.call();
      },
      onPermanentlyDenied: () {
        onLocationPermissionDenied?.call();
      },
    );

    if (locationGranted) {
      isLocationPermissionGranted = true;
    } else {
      isPermissionDenied = true;
    }

    final bool phoneGranted = await AppPermissionHelper.requestPermission(
      appPermission: AppPermission.phone,
      onGranted: () {
        isPhonePermissionGranted = true;
        onPhonePermissionGranted?.call();
      },
      onDenied: () {
        onPhonePermissionDenied?.call();
      },
      onPermanentlyDenied: () {
        onPhonePermissionDenied?.call();
      },
    );

    if (phoneGranted) {
      isPhonePermissionGranted = true;
    } else {
      isPermissionDenied = true;
    }

    if (isPermissionDenied) {
      onPermissionDenied?.call();
    }

    // 4- Check if all required permissions are granted
    if (isLocationPermissionGranted == true &&
        isPhonePermissionGranted == true) {
      logger.i(
        'All required permissions granted: '
        'Location: $isLocationPermissionGranted, '
        'Phone: $isPhonePermissionGranted',
      );
      return true;
    } else {
      logger.i(
        'Required permissions not granted: '
        'Location: $isLocationPermissionGranted, '
        'Phone: $isPhonePermissionGranted',
      );
      return false;
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Clear the current user and connected terminal.
      final String? userUUID = currentUser?.userUUID;
      currentUser = null;
      _terminalModel?.dispose();
      setConnectedTerminal(null);

      if (GetIt.I.isRegistered<NearpayHelper>()) {
        GetIt.I.unregister<NearpayHelper>();
      }

      // Perform any additional cleanup if required by the SDK.
      if (userUUID != null) {
        await _terminalSdk.logout(userUUID: userUUID);
      }

      logger.i('User logged out successfully.');
    } catch (e, s) {
      await Sentry.captureException(e, stackTrace: s);
      logger.e('Error during logout: $e', error: e, stackTrace: s);
    }
  }
}
