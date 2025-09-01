import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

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
  // Whether to show the sheet when flexible update reaches the 'downloaded' state (recommended for flexible updates)
  final bool showOnDownloaded;

  AppUpdateService({this.showOnDownloaded = true});

  StreamSubscription<PlayxDownloadInfo?>? _downloadSub;
  bool _hasShownInstalledSheet = false;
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
      debugPrint('Update check already in progress, skipping.');
      return;
    }
    _isCheckingForUpdate = true;

    try {
      // Try to get context with retry mechanism
      final BuildContext? ctx = await _getValidContext();
      if (ctx == null) {
        debugPrint(
          'No navigator context available for in-app update after retries.',
        );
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
        debugPrint(
          'In-app updates not specifically handled for this platform.',
        );
        if (!kDebugMode) {
          await Sentry.captureException('Not supported platform for updates');
        }
      }
    } catch (e, st) {
      debugPrint('Exception while checking/showing in-app update: $e\n$st');
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _isCheckingForUpdate = false;
    }
  }

  /// Attempts to get a valid BuildContext with retry mechanism
  Future<BuildContext?> _getValidContext() async {
    _contextRetryAttempts = 0;

    while (_contextRetryAttempts < _maxContextRetryAttempts) {
      final BuildContext? ctx = globalAppRouter.navigatorKey.currentContext;

      if (ctx != null && ctx.mounted) {
        debugPrint(
          'Valid context found on attempt ${_contextRetryAttempts + 1}',
        );
        return ctx;
      }

      _contextRetryAttempts++;
      debugPrint(
        'Context not ready, attempt $_contextRetryAttempts/$_maxContextRetryAttempts',
      );

      // Wait with exponential backoff
      final int delayMs = _contextRetryAttempts <= 5
          ? _contextRetryAttempts *
              200 // 200ms, 400ms, 600ms, 800ms, 1000ms for first 5 attempts
          : 1000 +
              (_contextRetryAttempts - 5) *
                  500; // Then 1500ms, 2000ms, 2500ms, etc.

      await Future.delayed(Duration(milliseconds: delayMs));
    }

    debugPrint(
      'Failed to get valid context after $_maxContextRetryAttempts attempts',
    );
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
      debugPrint('Context not mounted for Android update flow');
      return;
    }

    _startListeningToFlexibleDownload(ctx);
    try {
      final PlayxVersionUpdateResult<bool> result = ctx.mounted
          ? kDebugMode
              ? await _showFakeInAppUpdateDialog(ctx)
              : await PlayxVersionUpdate.showInAppUpdateDialog(
                  context: ctx,
                  type: PlayxAppUpdateType.flexible,
                  iosOptions: PlayxUpdateOptions(iosBundleId: 'com.threepoles.shareek'),
                )
          : PlayxVersionUpdateResult<bool>.error(
              PlayxVersionUpdateError.fromInAppUpdateErrorCode(
                'context_not_mounted',
                'Context not mounted when calling update dialog.',
              ),
            );

      result.when(
        success: (bool isShown) {
          debugPrint('showInAppUpdateDialog returned: isShown=$isShown');
        },
        error: (PlayxVersionUpdateError error) async {
          debugPrint('showInAppUpdateDialog error: ${error.message}');
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      debugPrint('Exception while invoking showInAppUpdateDialog: $e\n$st');
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  Future<void> _handleIosUpdateFlow(BuildContext context) async {
    debugPrint('Checking for iOS update...');
    try {
      final PlayxVersionUpdateResult<PlayxVersionUpdateInfo> updateInfoResult =
          await PlayxVersionUpdate.checkVersion();

      await updateInfoResult.when(
        success: (PlayxVersionUpdateInfo updateInfo) async {
          if (updateInfo.canUpdate) {
            debugPrint('iOS Update available: ${updateInfo.newVersion}');
            _hasShownInstalledSheet = true;
            _scheduleSheetDisplay(
              storeUrl: updateInfo.storeUrl,
            );
          } else {
            debugPrint('No iOS update available.');
          }
        },
        error: (PlayxVersionUpdateError error) async {
          debugPrint('Failed to check for iOS update: ${error.message}');
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      debugPrint('Exception while checking iOS update: $e\n$st');
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  Future<PlayxVersionUpdateResult<bool>> _showFakeInAppUpdateDialog(
    BuildContext context,
  ) async {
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
      debugPrint('Error cancelling download subscription: $e');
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
      debugPrint('Error cancelling timer: $e');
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
          if (info == null) return;
          debugPrint('Fake download status update: ${info.status}');
          switch (info.status) {
            case PlayxDownloadStatus.installed:
              // 'installed' generally means the update has been applied (after restart), no sheet needed.
              debugPrint('Update status: installed (no sheet expected).');
              _safelyCancelDownloadSubscription();
              break;
            case PlayxDownloadStatus.downloaded:
              if (showOnDownloaded) {
                _safelyCancelDownloadSubscription();
                if (_hasShownInstalledSheet) {
                  debugPrint('Downloaded sheet already shown, skipping.');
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
              debugPrint('Flexible update failed or canceled: ${info.status}');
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
          debugPrint('Flexible download stream error: $err');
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
          if (info == null) return;
          debugPrint('Download status update: ${info.status}');
          switch (info.status) {
            case PlayxDownloadStatus.installed:
              debugPrint('Update status: installed (post-restart).');
              _safelyCancelDownloadSubscription();
              break;
            case PlayxDownloadStatus.downloaded:
              if (showOnDownloaded) {
                _safelyCancelDownloadSubscription();
                if (_hasShownInstalledSheet) {
                  debugPrint('Downloaded sheet already shown, skipping.');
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
              debugPrint('Flexible update failed or canceled: ${info.status}');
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
          debugPrint('Flexible download stream error: $err');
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
    debugPrint('Scheduling sheet display...');
    if (_userDeferredUpdate) {
      debugPrint('User deferred update; skipping sheet scheduling.');
      return;
    }
    if (!_hasShownInstalledSheet) {
      _hasShownInstalledSheet = true;
    }

    // Use a more robust approach for scheduling
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Small delay to ensure the widget tree is fully built
      await Future.delayed(const Duration(milliseconds: 100));

      _attemptToShowSheet(
        attempt: 1,
        storeUrl: storeUrl,
      );
    });

    SchedulerBinding.instance.scheduleFrame();
  }

  Future<void> _attemptToShowSheet({
    int attempt = 1,
    int maxAttempts = 10,
    String? storeUrl,
  }) async {
    debugPrint('Attempting to show sheet (attempt $attempt/$maxAttempts)');

    if (_userDeferredUpdate) {
      debugPrint('User deferred update; aborting further sheet attempts.');
      return;
    }

    // Use the improved context getter
    final BuildContext? navCtx = await _getValidContext();

    if (navCtx != null && navCtx.mounted) {
      debugPrint('Context is valid, showing sheet now');
      if (navCtx.mounted) {
        showInstalledSheet(
          navCtx,
          storeUrl: storeUrl,
        );
      }
      return;
    }

    if (attempt < maxAttempts) {
      debugPrint('Context not ready, scheduling retry in ${attempt * 500}ms');
      _showSheetTimer = Timer(Duration(milliseconds: attempt * 500), () {
        _attemptToShowSheet(
          attempt: attempt + 1,
          maxAttempts: maxAttempts,
          storeUrl: storeUrl,
        );
      });
    } else {
      debugPrint('Failed to show sheet after $maxAttempts attempts');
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

  void showInstalledSheet(
    BuildContext context, {
    String? storeUrl,
  }) {
    try {
      final BuildContext navCtx =
          globalAppRouter.navigatorKey.currentContext ?? context;
      if (!navCtx.mounted) {
        debugPrint('No valid navigator context to show installed sheet.');
        if (!kDebugMode) {
          Sentry.captureException(
            'No valid navigator context to show installed sheet.',
          );
        }
        _hasShownInstalledSheet = false;
        return;
      }

      debugPrint('Showing installed sheet now');
      CustomBottomSheet.show(
        context,
        height: 400,
        useRootNavigator: true,
        title: storeUrl == null
            ? LocaleKeys.update_ready.tr()
            : LocaleKeys.update_available.tr(),
        widget: (BuildContext ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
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
                    ? LocaleKeys.update_ready_desc.tr()
                    : LocaleKeys.update_available_desc.tr(),
                style: const TextStyle(fontSize: 15.0),
                softWrap: true,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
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
                            ? LocaleKeys.restart_now.tr()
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
      ).whenComplete(() {
        // Mark that user explicitly deferred this update session.
        _userDeferredUpdate = true;
        // Cancel any pending timer retries.
        _safelyCancelTimer();
      });
    } catch (e, st) {
      debugPrint('Failed to show installed sheet: $e');
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
      _hasShownInstalledSheet = false;
    }
  }

  Future<void> _completeIosUpdate(String storeUrl) async {
    try {
      final PlayxVersionUpdateResult<bool> res =
          await PlayxVersionUpdate.openStore(
        storeUrl: storeUrl,
      );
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
      debugPrint('Exception opening store: $e\n$st');
      if (!kDebugMode) {
        await Sentry.captureException(
          e,
          stackTrace: st,
        );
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
          debugPrint('completeFlexibleUpdate() result: $started');
          _userDeferredUpdate = false;
        },
        error: (PlayxVersionUpdateError error) async {
          debugPrint('completeFlexibleUpdate error: ${error.message}');
          if (!kDebugMode) {
            await Sentry.captureException(error);
          }
        },
      );
    } catch (e, st) {
      debugPrint('Exception on completeFlexibleUpdate: $e\n$st');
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
        debugPrint('No valid context available for pending update check.');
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
            debugPrint(
              'Pending update found but sheet already shown, skipping.',
            );
          }
        },
        error: (PlayxVersionUpdateError err) async {
          debugPrint('isFlexibleUpdateNeedToBeInstalled error: ${err.message}');
          if (!kDebugMode) {
            await Sentry.captureException(err);
          }
        },
      );
    } catch (e, st) {
      debugPrint('Error checking pending flexible update: $e');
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
      debugPrint('Error closing fake download controller: $e');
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
