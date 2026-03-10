import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:toastification/toastification.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

/// Helper used by both home and onboarding (or any other screen) to show
/// a web-only toast encouraging the user to download the native app.
///
/// The function checks the current user preference and records a dismiss
/// action so that the card doesn't reappear during the same session or
/// thereafter.
Future<void> showDownloadAppToast(BuildContext context) async {
  if (!kIsWeb) {
    logger.d('showDownloadAppToast: not web, skipping');
    return;
  }

  // final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();
  // final UserPreferences prefs = userSettingsCubit.state.userPreferences;
  // final bool showPref = prefs.showDownloadAppCard;
  // if (!showPref) {
  //   return;
  // }

  // // once-per-session guard (stored in-memory)
  // if (_DownloadAppToastState._shown) {
  //   return;
  // }
  // _DownloadAppToastState._shown = true;

  final ThemeData theme = context.appTheme;
  final String appUrl = FirebaseRemoteConfig.instance.getString(
    RemoteConfigKeys.appUrl,
  );
  logger.d('showDownloadAppToast: fetched remote config appUrl=$appUrl');
  final Uri? parsedAppUrl = Uri.tryParse(appUrl);
  if (parsedAppUrl == null) logger.w('showDownloadAppToast: invalid appUrl');

  void stopShowingToast() {
    // final AppServices appServices = GetIt.I<AppServices>();
    // final UserPreferences updated = prefs.copyWith(showDownloadAppCard: false);
    // appServices.updateUserPreferences(updated);
    // userSettingsCubit.updateUserPreferences(updated);
  }

  logger.i('showDownloadAppToast: presenting toast');
  toastification.showCustom(
    context: context,
    autoCloseDuration: const Duration(seconds: 10),
    alignment: context.isLargerThanMobile
        ? const Alignment(-0.8, 0.80)
        : const Alignment(0, 0.80),
    dismissDirection: DismissDirection.vertical,
    builder: (BuildContext context, ToastificationItem item) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x26000000),
            offset: Offset(0, -4),
            blurRadius: 50,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isLargerThanMobile ? 500 : double.infinity,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: PlatformMessageCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(12),
              leading: Column(
                spacing: 14,
                children: <Widget>[
                  Icon(
                    Icons.phone_iphone_rounded,
                    size: 30,
                    color: theme.colorScheme.primary,
                  ),

                  if (parsedAppUrl != null)
                    SizedBox(
                      width: context.isLargerThanMobile ? 80 : 60,
                      height: context.isLargerThanMobile ? 80 : 60,
                      child: PrettyQrView.data(
                        data: parsedAppUrl.toString(),
                        decoration: const PrettyQrDecoration(
                          // ignore: experimental_member_use
                          shape: PrettyQrShape.custom(
                            PrettyQrSquaresSymbol(color: kTealColor),
                            finderPattern: PrettyQrSmoothSymbol(
                              color: kPrimaryColor,
                            ),
                            alignmentPatterns: PrettyQrDotsSymbol(
                              color: kPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(LocaleKeys.download_app.tr()),
              description: Text(LocaleKeys.try_platform_message.tr()),
              primaryActionText: LocaleKeys.download.tr(),
              secondaryActionText: LocaleKeys.continue_in_browser.tr(),
              onPrimaryAction: () {
                logger.i('download toast primary tapped');
                toastification.dismiss(item);
                if (parsedAppUrl != null) {
                  launchUrl(
                    parsedAppUrl,
                    mode: LaunchMode.externalApplication,
                  ).then((_) => stopShowingToast()).catchError((_) {});
                }
              },
              onSecondaryAction: () {
                logger.i('download toast secondary tapped');
                toastification.dismiss(item);
                stopShowingToast();
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _DownloadAppToastState {
  static bool _shown = false;
}
