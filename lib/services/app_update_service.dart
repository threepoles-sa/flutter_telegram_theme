import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/global.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class AppUpdateService {
  static StreamSubscription<PlayxDownloadInfo?>? _downloadSub;

  static Future<void> checkAndShowPlayInAppUpdate() async {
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

    try {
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
    }
  }

  static void _startListeningToFlexibleDownload(BuildContext context) {
    _downloadSub?.cancel();

    _downloadSub = PlayxVersionUpdate.listenToFlexibleDownloadUpdate().listen(
      (PlayxDownloadInfo? info) {
        if (info == null) {
          return;
        }

        switch (info.status) {
          case PlayxDownloadStatus.installed:
            _downloadSub?.cancel();
            _downloadSub = null;
            final BuildContext? navCtx =
                globalAppRouter.navigatorKey.currentContext ?? context;
            if (navCtx == null) {
              debugPrint('No navigator available to show installed sheet.');
              if (!kDebugMode) {
                Sentry.captureException(
                  'No navigator available to show installed sheet.',
                );
              }
              return;
            }
            showInstalledSheet(navCtx);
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

  static void showInstalledSheet(BuildContext context) {
    try {
      final BuildContext? navCtx =
          globalAppRouter.navigatorKey.currentContext ?? context;
      if (navCtx == null) {
        debugPrint('No navigator context to show installed sheet.');
        if (!kDebugMode) {
          Sentry.captureException(
            'No navigator context to show installed sheet.',
          );
        }
        return;
      }

      showModalBottomSheet<void>(
        context: navCtx,
        useRootNavigator: true,
        isDismissible: true,
        enableDrag: true,
        builder: (BuildContext ctx) => SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Lottie.asset(
                  'assets/lottie/update.json',
                  height: 80,
                  width: 80,
                  repeat: true,
                  frameRate: FrameRate.max,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Update ready',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text(
                  'The update has been installed and is ready. Restart the app to apply the update.',
                  style: TextStyle(fontSize: 15.0),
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
                        if (kIsWeb ||
                            defaultTargetPlatform != TargetPlatform.android) {
                          debugPrint(
                            'completeFlexibleUpdate not applicable on this platform.',
                          );
                          return;
                        }

                        try {
                          final PlayxVersionUpdateResult<bool> res =
                              await PlayxVersionUpdate.completeFlexibleUpdate();
                          res.when(
                            success: (bool started) {
                              debugPrint(
                                'completeFlexibleUpdate() result: $started',
                              );
                            },
                            error: (PlayxVersionUpdateError error) async {
                              debugPrint(
                                'completeFlexibleUpdate error: ${error.message}',
                              );
                              if (!kDebugMode) {
                                await Sentry.captureException(error);
                              }
                            },
                          );
                        } catch (e, st) {
                          debugPrint(
                            'Exception on completeFlexibleUpdate: $e\n$st',
                          );
                          if (!kDebugMode) {
                            await Sentry.captureException(e, stackTrace: st);
                          }
                        }
                      },
                      child: const Text('Restart'),
                    ),
                  ],
                ),
              ],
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

  static Future<void> checkPendingFlexibleUpdateOnResume(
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
          if (needsInstall) {
            showInstalledSheet(navCtx);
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

  static void dispose() {
    _downloadSub?.cancel();
    _downloadSub = null;
  }
}
