import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Enum to specify the type of in-app update behavior
enum AppUpdateType {
  /// Flexible updates allow users to continue using the app while downloading
  /// and can defer the update installation
  flexible,

  /// Immediate/permanent updates force users to update before continuing
  /// to use the app - no deferral option
  immediate,
}

/// Service for handling in-app updates on Android and iOS platforms.
///
/// This service provides:
/// - Flexible in-app updates for Android using Google Play's in-app update API
/// - App Store redirects for iOS updates
/// - Robust context handling with retry mechanisms
/// - Automatic update checking with proper timing
/// - Debug mode simulation for testing
///
/// Key improvements:
/// - Context availability checking with exponential backoff retry
/// - Better timing for update checks to avoid navigation context issues
/// - Improved error handling and logging
/// - Fallback mechanisms when navigation context is not immediately available
class AppUpdateService {
  static const String _updateLottieAsset = 'assets/lottie/update.json';
  static const String _forceUpdateLottieAsset =
      'assets/lottie/force_update.json';
  static const String _defaultMinimumVersion = '1.0.0';

  // Whether to show the sheet when flexible update reaches the 'downloaded' state (recommended for flexible updates)
  final bool showOnDownloaded;
  // The type of update to perform (determined automatically based on Firebase Remote Config)
  AppUpdateType? _updateType;

  AppUpdateService({this.showOnDownloaded = true});

  StreamSubscription<PlayxDownloadInfo?>? _downloadSub;
  bool _hasShownInstalledSheet = false;
  bool _hasShownForceUpdatePage = false;
  // Debug-only flag to force show the custom force update page without
  // relying on store checks. Set by simulateImmediateUpdate().
  bool _debugForceShowForcePage = false;
  bool _isCheckingForUpdate = false;
  Timer? _showSheetTimer;
  StreamController<PlayxDownloadInfo?>? _fakeDownloadController;
  int _contextRetryAttempts = 0;
  static const int _maxContextRetryAttempts = 20;
  // Tracks if the user explicitly deferred (pressed "Later") so we don't
  // immediately re-show the sheet in the same session / until next update cycle.
  bool _userDeferredUpdate = false;

  Future<void> checkAndShowPlayInAppUpdate() async {
    if (_isCheckingForUpdate) {
      return;
    }
    _isCheckingForUpdate = true;

    try {
      // Determine update type based on version comparison
      await _determineUpdateType();

      // Centralized debug simulation toggle
      if (kDebugMode) {
        _debugForceShowForcePage = _updateType == AppUpdateType.immediate;
      } else {
        _debugForceShowForcePage = false;
      }

      // Try to get context with retry mechanism
      final BuildContext? ctx = await _getValidContext();
      if (ctx == null) {
        if (!kDebugMode) {
          await Sentry.captureException(
            'No navigator context available for in-app update after retries.',
          );
        }
        return;
      }

      if (defaultTargetPlatform == TargetPlatform.android) {
        await _handleAndroidUpdateFlow(ctx);
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _handleIosUpdateFlow(ctx);
      } else {
        if (!kDebugMode) {
          await Sentry.captureException('Not supported platform for updates');
        }
      }
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _isCheckingForUpdate = false;
    }
  }

  /// Determines update type based on Firebase Remote Config and current app version
  Future<void> _determineUpdateType() async {
    try {
      // Get current app version
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String currentVersion = packageInfo.version;

      // Get minimum required version from Firebase Remote Config (already fetched)
      final String minimumVersion = _getMinimumVersionFromRemoteConfig();

      // Validate versions before comparison
      if (currentVersion.isEmpty) {
        _updateType = AppUpdateType.flexible;
        return;
      }

      if (minimumVersion.isEmpty || minimumVersion == _defaultMinimumVersion) {
        _updateType = AppUpdateType.flexible;
        return;
      }

      // Compare versions
      final bool isVersionBelowMinimum = _isVersionBelow(
        currentVersion: currentVersion,
        minimumVersion: minimumVersion,
      );

      _updateType = isVersionBelowMinimum
          ? AppUpdateType.immediate
          : AppUpdateType.flexible;
    } catch (e) {
      // Default to flexible update if there's an error
      _updateType = AppUpdateType.flexible;
    }
  }

  /// Gets minimum app version from Firebase Remote Config
  String _getMinimumVersionFromRemoteConfig() {
    try {
      final String key = defaultTargetPlatform == TargetPlatform.android
          ? RemoteConfigKeys.minimumAppVersionAndroid
          : RemoteConfigKeys.minimumAppVersionIOS;
      // Get the minimum version (should already be fetched and activated)
      final String minimumVersion = FirebaseRemoteConfig.instance.getString(
        key,
      );

      return minimumVersion.isEmpty ? _defaultMinimumVersion : minimumVersion;
    } catch (e) {
      return _defaultMinimumVersion;
    }
  }

  /// FOR TESTING ONLY: Force immediate update simulation
  /// Call this method in debug mode to test the immediate update flow
  void simulateImmediateUpdate() {
    if (!kDebugMode) {
      return;
    }

    _updateType = AppUpdateType.immediate;
    _debugForceShowForcePage = true;

    // Trigger update check
    checkForUpdateWhenReady();
  }

  /// FOR TESTING ONLY: Force flexible update simulation
  void simulateFlexibleUpdate() {
    if (!kDebugMode) {
      return;
    }
    _updateType = AppUpdateType.flexible;

    // Trigger update check
    checkForUpdateWhenReady();
  }

  /// Compares two version strings
  /// Returns true if currentVersion < minimumVersion
  bool _isVersionBelow({
    required String currentVersion,
    required String minimumVersion,
  }) {
    try {
      final List<int> currentParts = _parseVersion(currentVersion);
      final List<int> minimumParts = _parseVersion(minimumVersion);

      // Compare each part (major, minor, patch)
      for (int i = 0; i < 3; i++) {
        if (currentParts[i] < minimumParts[i]) {
          return true; // Current version is below minimum
        } else if (currentParts[i] > minimumParts[i]) {
          return false; // Current version is above minimum
        }
        // If equal, continue to next part
      }

      // Versions are equal, so current is not below minimum
      return false;
    } catch (e) {
      debugPrint('Error comparing versions: $e');
      // Default to false (flexible update) if comparison fails
      return false;
    }
  }

  /// Parses version string (e.g., "1.2.3") into list of integers [1, 2, 3]
  List<int> _parseVersion(String version) {
    // Remove any non-numeric characters except dots (e.g., "1.2.3-beta" → "1.2.3")
    final String cleanVersion = version.split('-')[0].split('+')[0];

    final List<String> parts = cleanVersion.split('.');
    final List<int> intParts = <int>[];

    // Ensure we have exactly 3 parts (major.minor.patch)
    for (int i = 0; i < 3; i++) {
      if (i < parts.length) {
        intParts.add(int.tryParse(parts[i]) ?? 0);
      } else {
        intParts.add(0); // Default to 0 if part is missing
      }
    }

    return intParts;
  }

  /// Attempts to get a valid BuildContext with retry mechanism
  Future<BuildContext?> _getValidContext() async {
    _contextRetryAttempts = 0;

    while (_contextRetryAttempts < _maxContextRetryAttempts) {
      final BuildContext? ctx = globalAppRouter.navigatorKey.currentContext;

      if (ctx != null && ctx.mounted) {
        return ctx;
      }

      _contextRetryAttempts++;

      // Wait with exponential backoff
      final int delayMs = _contextRetryAttempts <= 5
          ? _contextRetryAttempts *
                200 // 200ms, 400ms, 600ms, 800ms, 1000ms for first 5 attempts
          : 1000 +
                (_contextRetryAttempts - 5) *
                    500; // Then 1500ms, 2000ms, 2500ms, etc.

      await Future.delayed(Duration(milliseconds: delayMs));
    }
    return null;
  }

  /// Checks if the app is ready for update dialogs
  bool _isAppReadyForUpdates() {
    final BuildContext? ctx = globalAppRouter.navigatorKey.currentContext;
    return ctx != null &&
        ctx.mounted &&
        WidgetsBinding.instance.hasScheduledFrame == false;
  }

  /// Public method to check for updates with better timing
  Future<void> checkForUpdateWhenReady() async {
    // Wait a bit for the app to stabilize
    await Future.delayed(const Duration(milliseconds: 500));

    if (_isAppReadyForUpdates()) {
      await checkAndShowPlayInAppUpdate();
    } else {
      // Schedule check for later
      Timer(const Duration(seconds: 2), () async {
        await checkAndShowPlayInAppUpdate();
      });
    }
  }

  Future<void> _handleAndroidUpdateFlow(BuildContext ctx) async {
    if (!ctx.mounted) {
      return;
    }

    // For flexible updates: native Play Core UI + our sheet on download
    // For immediate (force) updates: show custom full-screen page (Flutter UI)
    if (_updateType == AppUpdateType.flexible) {
      _startListeningToFlexibleDownload(ctx);
    } else {
      await _showForceUpdatePage(ctx);
      return; // Do not proceed to native dialog for immediate
    }

    try {
      // Show native Play Core dialog (this is the main update prompt)
      final PlayxVersionUpdateResult<bool> result = ctx.mounted
          ? kDebugMode
                ? await _showFakeInAppUpdateDialog(ctx)
                : await PlayxVersionUpdate.showInAppUpdateDialog(
                    context: ctx,
                    type: PlayxAppUpdateType.flexible,
                  )
          : PlayxVersionUpdateResult<bool>.error(
              PlayxVersionUpdateError.fromInAppUpdateErrorCode(
                'context_not_mounted',
                'Context not mounted when calling update dialog.',
              ),
            );

      result.when(
        success: (bool isShown) {
          // No-op; native dialog handled by Play Core
        },
        error: (PlayxVersionUpdateError error) async {
          if (_updateType == AppUpdateType.flexible) {
            if (!kDebugMode) {
              await Sentry.captureException(error);
            }
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  Future<void> _handleIosUpdateFlow(BuildContext context) async {
    try {
      final PlayxVersionUpdateResult<PlayxVersionUpdateInfo> updateInfoResult =
          await PlayxVersionUpdate.checkVersion();

      await updateInfoResult.when(
        success: (PlayxVersionUpdateInfo updateInfo) async {
          if (updateInfo.canUpdate) {
            if (_updateType == AppUpdateType.immediate) {
              await _showForceUpdatePage(context);
            } else {
              _hasShownInstalledSheet = true;
              // Flexible update: show our bottom sheet with link to App Store
              _scheduleSheetDisplay(storeUrl: updateInfo.storeUrl);
            }
          } else {
            // No update available
          }
        },
        error: (PlayxVersionUpdateError error) async {
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  /// Shows a custom full-screen force update page (Flutter UI) on both Android and iOS.
  /// Uses PlayxUpdatePage with non-dismissible options and blocks back navigation.
  Future<void> _showForceUpdatePage(BuildContext context) async {
    if (_hasShownForceUpdatePage) {
      return;
    }

    try {
      final String minVersion = _getMinimumVersionFromRemoteConfig();

      // In debug simulation we want to always show the page, even if the store
      // doesn't have a higher version yet. We can do that by overriding
      // checkVersion inputs to guarantee canUpdate=true.
      final PlayxVersionUpdateResult<PlayxVersionUpdateInfo>
      result = await PlayxVersionUpdate.checkVersion(
        options: PlayxUpdateOptions(
          // Use the real minVersion in release; in debug we still include it.
          minVersion: minVersion.isNotEmpty ? minVersion : null,
          // If we are simulating, force a higher newVersion and forceUpdate.
          // This makes canUpdate true and the page will render without Play Store.
          newVersion: kDebugMode && _debugForceShowForcePage ? '999.0.0' : null,
          forceUpdate: kDebugMode && _debugForceShowForcePage ? true : null,
        ),
      );

      await result.when(
        success: (PlayxVersionUpdateInfo info) async {
          if (!info.canUpdate) {
            return;
          }

          _hasShownForceUpdatePage = true;
          if (!context.mounted) {
            return;
          }
          await Navigator.of(context)
              .push(
                MaterialPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (BuildContext ctx) => PopScope(
                    canPop: false,
                    child: PlayxUpdatePage(
                      versionUpdateInfo: info,
                      uiOptions: PlayxUpdateUIOptions(
                        displayType: PlayxUpdateDisplayType.pageOnForceUpdate,
                        isDismissible: false,
                        showDismissButtonOnForceUpdate: false,
                        leading: Padding(
                          padding: const EdgeInsets.all(80.0),
                          child: RotatedBox(
                            quarterTurns: 2,
                            child: Lottie.asset(
                              _forceUpdateLottieAsset,
                              height: 250,
                              repeat: true,
                              frameRate: FrameRate.max,
                            ),
                          ),
                        ),
                        title: (PlayxVersionUpdateInfo i) =>
                            LocaleKeys.update_available.tr(),
                        description: (PlayxVersionUpdateInfo i) =>
                            LocaleKeys.update_available_desc.tr(),
                        updateButtonText: LocaleKeys.update_now.tr(),
                        updateButtonStyle: ElevatedButton.styleFrom(),
                      ),
                    ),
                  ),
                ),
              )
              .then((_) {
                // reset flags to allow re-simulation if needed in debug
                _hasShownForceUpdatePage = false;
                _debugForceShowForcePage = false;
              });
        },
        error: (PlayxVersionUpdateError error) async {
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  Future<PlayxVersionUpdateResult<bool>> _showFakeInAppUpdateDialog(
    BuildContext _,
  ) async {
    // Simulate a short delay, then report that the dialog was shown successfully
    await Future<void>.delayed(const Duration(seconds: 1));
    return const PlayxVersionUpdateResult<bool>.success(true);
  }

  /// Safely cancels the download subscription with proper error handling
  void _safelyCancelDownloadSubscription() {
    try {
      if (_downloadSub != null) {
        _downloadSub!.cancel();
        _downloadSub = null;
      }
    } catch (e, st) {
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
      // Ensure the subscription is nullified even if cancellation fails
      _downloadSub = null;
    }
  }

  /// Safely cancels the show sheet timer with proper error handling
  void _safelyCancelTimer() {
    try {
      if (_showSheetTimer != null) {
        _showSheetTimer!.cancel();
        _showSheetTimer = null;
      }
    } catch (e, st) {
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
      // Ensure the timer is nullified even if cancellation fails
      _showSheetTimer = null;
    }
  }

  void _startListeningToFlexibleDownload(BuildContext context) {
    _safelyCancelDownloadSubscription();
    _safelyCancelTimer();
    _hasShownInstalledSheet = false;

    if (kDebugMode) {
      _fakeDownloadController =
          StreamController<PlayxDownloadInfo?>.broadcast();
      _downloadSub = _fakeDownloadController!.stream.listen(
        (PlayxDownloadInfo? info) {
          if (info == null) {
            return;
          }
          switch (info.status) {
            case PlayxDownloadStatus.installed:
              // 'installed' generally means the update has been applied (after restart), no sheet needed.
              _safelyCancelDownloadSubscription();
              break;
            case PlayxDownloadStatus.downloaded:
              if (showOnDownloaded) {
                _safelyCancelDownloadSubscription();
                if (_hasShownInstalledSheet) {
                  return;
                }
                _hasShownInstalledSheet = true;
                _scheduleSheetDisplay();
              }
              break;
            case PlayxDownloadStatus.downloading:
            case PlayxDownloadStatus.installing:
            case PlayxDownloadStatus.pending:
              // No-op; we could add progress UI here in future.
              break;
            case PlayxDownloadStatus.failed:
            case PlayxDownloadStatus.canceled:
              if (!kDebugMode) {
                Sentry.captureException(
                  Exception(
                    'Flexible update failed or canceled: ${info.status}',
                  ),
                );
              }
              _safelyCancelDownloadSubscription();
              break;
            default:
              break;
          }
        },
        onError: (err) async {
          if (!kDebugMode) {
            await Sentry.captureException(err);
          }
          _safelyCancelDownloadSubscription();
        },
      );

      _simulateDownloadFlow();
    } else {
      _downloadSub = PlayxVersionUpdate.listenToFlexibleDownloadUpdate().listen(
        (PlayxDownloadInfo? info) async {
          if (info == null) {
            return;
          }
          switch (info.status) {
            case PlayxDownloadStatus.installed:
              _safelyCancelDownloadSubscription();
              break;
            case PlayxDownloadStatus.downloaded:
              if (showOnDownloaded) {
                _safelyCancelDownloadSubscription();
                if (_hasShownInstalledSheet) {
                  return;
                }
                _hasShownInstalledSheet = true;
                _scheduleSheetDisplay();
              }
              break;
            case PlayxDownloadStatus.downloading:
            case PlayxDownloadStatus.installing:
            case PlayxDownloadStatus.pending:
              break;
            case PlayxDownloadStatus.failed:
            case PlayxDownloadStatus.canceled:
              if (!kDebugMode) {
                await Sentry.captureException(
                  Exception(
                    'Flexible update failed or canceled: ${info.status}',
                  ),
                );
              }
              _safelyCancelDownloadSubscription();
              break;
            default:
              break;
          }
        },
        onError: (err) async {
          if (!kDebugMode) {
            await Sentry.captureException(err);
          }
          _safelyCancelDownloadSubscription();
        },
      );
    }
  }

  void _simulateDownloadFlow() {
    Timer(const Duration(seconds: 2), () {
      _fakeDownloadController?.add(
        PlayxDownloadInfo(
          status: PlayxDownloadStatus.downloading,
          bytesDownloaded: 500000,
          totalBytesToDownload: 1000000,
          installErrorCode: 0,
        ),
      );
    });

    Timer(const Duration(seconds: 4), () {
      _fakeDownloadController?.add(
        PlayxDownloadInfo(
          status: PlayxDownloadStatus.downloaded,
          bytesDownloaded: 1000000,
          totalBytesToDownload: 1000000,
          installErrorCode: 0,
        ),
      );
    });

    // We intentionally skip emitting 'installed' here for simulation because
    // in real flexible updates the user triggers installation after seeing the sheet.
  }

  void triggerFakeInstalled() {
    if (kDebugMode && _fakeDownloadController != null) {
      // Simulate that download finished if not already.
      _fakeDownloadController?.add(
        PlayxDownloadInfo(
          status: PlayxDownloadStatus.downloaded,
          bytesDownloaded: 1000000,
          totalBytesToDownload: 1000000,
          installErrorCode: 0,
        ),
      );
    }
  }

  void _scheduleSheetDisplay({String? storeUrl}) {
    if (_userDeferredUpdate && _updateType == AppUpdateType.flexible) {
      return;
    }
    if (!_hasShownInstalledSheet) {
      _hasShownInstalledSheet = true;
    }

    // Use a more robust approach for scheduling
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Small delay to ensure the widget tree is fully built
      await Future.delayed(const Duration(milliseconds: 100));

      _attemptToShowSheet(attempt: 1, storeUrl: storeUrl);
    });

    SchedulerBinding.instance.scheduleFrame();
  }

  Future<void> _attemptToShowSheet({
    int attempt = 1,
    int maxAttempts = 10,
    String? storeUrl,
  }) async {
    if (_userDeferredUpdate && _updateType == AppUpdateType.flexible) {
      return;
    }

    // Use the improved context getter
    final BuildContext? navCtx = await _getValidContext();

    if (navCtx != null && navCtx.mounted) {
      showInstalledSheet(navCtx, storeUrl: storeUrl);
      return;
    }

    if (attempt < maxAttempts) {
      _showSheetTimer = Timer(Duration(milliseconds: attempt * 500), () {
        _attemptToShowSheet(
          attempt: attempt + 1,
          maxAttempts: maxAttempts,
          storeUrl: storeUrl,
        );
      });
    } else {
      if (!kDebugMode) {
        Sentry.captureException(
          Exception(
            'Failed to show installed sheet after $maxAttempts attempts',
          ),
        );
      }
      _hasShownInstalledSheet = false;
    }
  }

  /// Shows the "Restart to Install" sheet for flexible updates (Android)
  /// or "Update Available" sheet for iOS updates
  void showInstalledSheet(BuildContext context, {String? storeUrl}) {
    try {
      final BuildContext navCtx =
          globalAppRouter.navigatorKey.currentContext ?? context;
      if (!navCtx.mounted) {
        if (!kDebugMode) {
          Sentry.captureException(
            'No valid navigator context to show installed sheet.',
          );
        }
        _hasShownInstalledSheet = false;
        return;
      }
      final bool isPermanentUpdate = _updateType == AppUpdateType.immediate;

      CustomBottomSheet.show(
        context,
        height: 400,
        useRootNavigator: true,
        isDismissible:
            !isPermanentUpdate, // Prevent dismissal for permanent updates
        enableDrag:
            !isPermanentUpdate, // Prevent dragging for permanent updates
        title: isPermanentUpdate
            ? null
            : (storeUrl == null
                  ? LocaleKeys.update_ready.tr()
                  : LocaleKeys.update_available
                        .tr()), // No title for permanent updates to remove close button
        onCancel: isPermanentUpdate
            ? (_) {
                // Prevent closing for permanent updates - do nothing
              }
            : null, // Allow normal closing for flexible updates
        widget: (BuildContext ctx) => PopScope(
          canPop:
              !isPermanentUpdate, // Prevent back navigation for immediate updates
          onPopInvokedWithResult: (bool didPop, Object? result) {
            // Back blocked when permanent
          },
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Add title manually for permanent updates (without close button)
                if (isPermanentUpdate) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 10),
                    child: Text(
                      storeUrl == null
                          ? LocaleKeys.update_available.tr()
                          : LocaleKeys.update_available.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                Lottie.asset(
                  _updateLottieAsset,
                  height: 80,
                  width: 80,
                  repeat: true,
                  frameRate: FrameRate.max,
                ),
                kGap15,
                Text(
                  storeUrl == null
                      ? isPermanentUpdate
                            ? LocaleKeys.update_available_desc
                                  .tr() // iOS immediate: must update to continue
                            : LocaleKeys.update_ready_desc
                                  .tr() // Android flexible: downloaded, ready to install
                      : LocaleKeys.update_available_desc
                            .tr(), // iOS: redirect to App Store
                  style: const TextStyle(fontSize: 15.0),
                  softWrap: true,
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    // Only show "Later" button for flexible updates
                    if (!isPermanentUpdate) ...<Widget>[
                      Expanded(
                        child: ElevatedButton(
                          style: kElevatedOutlinedButtonTheme,
                          onPressed: () {
                            // Mark that user explicitly deferred this update session.
                            _userDeferredUpdate = true;
                            // Cancel any pending timer retries.
                            _safelyCancelTimer();
                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                          },
                          child: Text(LocaleKeys.later.tr()),
                        ),
                      ),
                      kHorizontalSpace,
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (ctx.mounted) {
                            Navigator.of(ctx).pop();
                          }

                          if (storeUrl != null) {
                            await _completeIosUpdate(storeUrl);
                          } else {
                            await _completeAndroidUpdate();
                          }
                        },
                        child: Text(
                          storeUrl == null
                              ? isPermanentUpdate
                                    ? LocaleKeys.update_now.tr()
                                    : LocaleKeys.restart_now.tr()
                              : LocaleKeys.update.tr(),
                          softWrap: true,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ).whenComplete(() {
        // Only mark as deferred for flexible updates
        if (!isPermanentUpdate) {
          // Mark that user explicitly deferred this update session.
          _userDeferredUpdate = true;
        }
        // Cancel any pending timer retries.
        _safelyCancelTimer();
      });
    } catch (e, st) {
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
      _hasShownInstalledSheet = false;
    }
  }

  Future<void> _completeIosUpdate(String storeUrl) async {
    try {
      final PlayxVersionUpdateResult<bool> res =
          await PlayxVersionUpdate.openStore(storeUrl: storeUrl);
      res.when(
        success: (bool opened) {
          debugPrint('openStore result: $opened');
          // Reset deferral state since user opted to update.
          _userDeferredUpdate = false;
        },
        error: (PlayxVersionUpdateError err) async {
          debugPrint('openStore error: ${err.message}');
          if (!kDebugMode) {
            await Sentry.captureException(err);
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _hasShownInstalledSheet = false;
    }
  }

  Future<void> _completeAndroidUpdate() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      debugPrint('completeFlexibleUpdate not applicable on this platform.');
      return;
    }

    try {
      final PlayxVersionUpdateResult<bool> res =
          await PlayxVersionUpdate.completeFlexibleUpdate();
      res.when(
        success: (bool started) {
          _userDeferredUpdate = false;
        },
        error: (PlayxVersionUpdateError error) async {
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _hasShownInstalledSheet = false;
    }
  }

  Future<void> checkPendingFlexibleUpdateOnResume(BuildContext context) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    // Use improved context handling
    BuildContext? navCtx = globalAppRouter.navigatorKey.currentContext;
    if (navCtx == null || !navCtx.mounted) {
      navCtx = context;
      if (!navCtx.mounted) {
        if (!kDebugMode) {
          await Sentry.captureException(
            'No valid context available for pending update check.',
          );
        }
        return;
      }
    }

    try {
      final PlayxVersionUpdateResult<bool> pending =
          await PlayxVersionUpdate.isFlexibleUpdateNeedToBeInstalled();
      pending.when(
        success: (bool needsInstall) {
          if (needsInstall && !_hasShownInstalledSheet) {
            _hasShownInstalledSheet = true;
            _scheduleSheetDisplay();
          } else if (needsInstall && _hasShownInstalledSheet) {
            // Already shown
          }
        },
        error: (PlayxVersionUpdateError err) async {
          if (!kDebugMode) {
            await Sentry.captureException(err);
          }
        },
      );
    } catch (e, st) {
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  void dispose() {
    _safelyCancelDownloadSubscription();
    _safelyCancelTimer();
    _hasShownInstalledSheet = false;
    _contextRetryAttempts = 0;

    // Safely close fake download controller
    try {
      _fakeDownloadController?.close();
    } catch (e, st) {
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _fakeDownloadController = null;
    }

    _userDeferredUpdate = false;

    if (GetIt.I.isRegistered<AppUpdateService>()) {
      GetIt.I.unregister<AppUpdateService>();
    }
  }
}
