import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/global.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Service for managing in-app updates using PlayX Version Update
///
/// This service is designed to work with GetIt dependency injection.
/// It handles:
/// - Checking for available updates
/// - Managing flexible update downloads
/// - Showing update notifications
/// - Handling update installation
///
/// ## Usage with GetIt:
/// ```dart
/// // Registration (done automatically in intro_view.dart):
/// GetIt.I.registerSingleton<AppUpdateService>(AppUpdateService());
///
/// // Usage:
/// AppUpdateService.checkAndShowInAppUpdate(); // Static convenience method
/// // OR
/// GetIt.I<AppUpdateService>().checkAndShowPlayInAppUpdate(); // Direct access
/// ```
///
/// ## Benefits of GetIt approach:
/// - Better testability (can inject mocks)
/// - Proper dependency management
/// - Follows app's existing DI pattern
/// - Easy to dispose and recreate if needed
class AppUpdateService {
  // Constants
  static const String _updateLottieAsset = 'assets/lottie/update.json';

  StreamSubscription<PlayxDownloadInfo?>? _downloadSub;
  bool _hasShownInstalledSheet = false;
  bool _isCheckingForUpdate = false;
  Timer? _showSheetTimer; // Timer for delayed sheet display

  /// Checks for and shows in-app update dialog with flexible update type
  Future<void> checkAndShowPlayInAppUpdate() async {
    if (_isCheckingForUpdate) {
      debugPrint('Update check already in progress, skipping.');
      return;
    }

    _isCheckingForUpdate = true;

    try {
      final BuildContext? ctx = globalAppRouter.navigatorKey.currentContext;
      if (ctx == null) {
        debugPrint('No navigator context available for in-app update.');
        if (!kDebugMode) {
          await Sentry.captureException(
            'No navigator context available for in-app update.',
          );
        }
        return;
      }

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        _startListeningToFlexibleDownload(ctx);
      }

      final PlayxVersionUpdateResult<bool> result =
          await PlayxVersionUpdate.showInAppUpdateDialog(
        context: ctx,
        type: PlayxAppUpdateType.flexible,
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
      debugPrint('Exception while showing in-app update dialog: $e\n$st');
      if (!kDebugMode) {
        await Sentry.captureException(e, stackTrace: st);
      }
    } finally {
      _isCheckingForUpdate = false;
    }
  }

  void _startListeningToFlexibleDownload(BuildContext context) {
    _downloadSub?.cancel();
    _showSheetTimer?.cancel(); // Cancel any existing timer
    _hasShownInstalledSheet = false; // Reset flag for new download session

    _downloadSub = PlayxVersionUpdate.listenToFlexibleDownloadUpdate().listen(
      (PlayxDownloadInfo? info) {
        if (info == null) {
          return;
        }

        debugPrint('Download status update: ${info.status}');

        switch (info.status) {
          case PlayxDownloadStatus.installed:
            _downloadSub?.cancel();
            _downloadSub = null;

            // Prevent showing the sheet multiple times for the same update
            if (_hasShownInstalledSheet) {
              debugPrint('Installed sheet already shown, skipping.');
              return;
            }

            _hasShownInstalledSheet = true;
            _scheduleSheetDisplay();
            break;

          case PlayxDownloadStatus.downloaded:
          case PlayxDownloadStatus.downloading:
          case PlayxDownloadStatus.installing:
          case PlayxDownloadStatus.pending:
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
            _downloadSub?.cancel();
            _downloadSub = null;
            break;

          default:
            break;
        }
      },
      onError: (err) {
        debugPrint('Flexible download stream error: $err');
        if (!kDebugMode) {
          Sentry.captureException(err);
        }
        _downloadSub?.cancel();
        _downloadSub = null;
      },
    );
  }

  /// Schedules the sheet display with multiple retry attempts
  void _scheduleSheetDisplay() {
    debugPrint('Scheduling sheet display...');

    // First attempt immediately after next frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptToShowSheet(attempt: 1);
    });
  }

  /// Attempts to show the sheet with retry logic
  void _attemptToShowSheet({int attempt = 1, int maxAttempts = 10}) {
    debugPrint('Attempting to show sheet (attempt $attempt/$maxAttempts)');

    final BuildContext? navCtx = globalAppRouter.navigatorKey.currentContext;

    if (navCtx != null && navCtx.mounted) {
      debugPrint('Context is valid, showing sheet now');
      showInstalledSheet(navCtx);
      return;
    }

    // Context not ready, retry if we haven't reached max attempts
    if (attempt < maxAttempts) {
      debugPrint('Context not ready, scheduling retry in ${attempt * 500}ms');
      _showSheetTimer = Timer(Duration(milliseconds: attempt * 500), () {
        _attemptToShowSheet(attempt: attempt + 1, maxAttempts: maxAttempts);
      });
    } else {
      debugPrint('Failed to show sheet after $maxAttempts attempts');
      if (!kDebugMode) {
        Sentry.captureException(
          Exception(
              'Failed to show installed sheet after $maxAttempts attempts'),
        );
      }
    }
  }

  void showInstalledSheet(BuildContext context) {
    try {
      final BuildContext? navCtx =
          globalAppRouter.navigatorKey.currentContext ?? context;
      if (navCtx == null || !navCtx.mounted) {
        debugPrint('No valid navigator context to show installed sheet.');
        if (!kDebugMode) {
          Sentry.captureException(
            'No valid navigator context to show installed sheet.',
          );
        }
        return;
      }

      debugPrint('Showing installed sheet now');

      showModalBottomSheet<void>(
        context: navCtx,
        useRootNavigator: true,
        isDismissible: true,
        enableDrag: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext ctx) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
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
                  const SizedBox(height: 8),
                  const Text(
                    'Update ready',
                    style:
                        TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The update has been installed and is ready. Restart the app to apply the update.',
                    style: TextStyle(fontSize: 15.0),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                        },
                        child: const Text('Later'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          await _completeFlexibleUpdate();
                        },
                        child: const Text('Restart'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e, st) {
      debugPrint('Failed to show installed sheet: $e');
      if (!kDebugMode) {
        Sentry.captureException(e, stackTrace: st);
      }
    }
  }

  /// Handles the flexible update completion
  Future<void> _completeFlexibleUpdate() async {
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
    }
  }

  Future<void> checkPendingFlexibleUpdateOnResume(
    BuildContext context,
  ) async {
    final BuildContext? navCtx =
        globalAppRouter.navigatorKey.currentContext ?? context;
    if (navCtx == null ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      if (navCtx == null) {
        debugPrint('No navigator context available for pending update check.');
        if (!kDebugMode) {
          await Sentry.captureException(
            'No navigator context available for pending update check.',
          );
        }
      }
      return;
    }

    try {
      final PlayxVersionUpdateResult<bool> pending =
          await PlayxVersionUpdate.isFlexibleUpdateNeedToBeInstalled();
      pending.when(
        success: (bool needsInstall) {
          if (needsInstall && !_hasShownInstalledSheet) {
            _hasShownInstalledSheet = true;
            // Use the same retry logic for resume scenarios
            _scheduleSheetDisplay();
          } else if (needsInstall && _hasShownInstalledSheet) {
            debugPrint(
                'Pending update found but sheet already shown, skipping.');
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
    _downloadSub?.cancel();
    _downloadSub = null;
    _showSheetTimer?.cancel();
    _showSheetTimer = null;
    _hasShownInstalledSheet = false; // Reset flag on disposal

    // Unregister from GetIt
    if (GetIt.I.isRegistered<AppUpdateService>()) {
      GetIt.I.unregister<AppUpdateService>();
    }
  }
}
