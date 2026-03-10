import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/platform_message_card.dart';

/// A card shown on the home screen (web only) that encourages the user to
/// download the native app.  It mirrors the logic previously used in the
/// toast helper but is rendered inline as a section.
class HomeInstallCard extends StatelessWidget {
  const HomeInstallCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();
    final ThemeData theme = context.appTheme;
    final String appUrl = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.appUrl,
    );
    final Uri? parsedAppUrl = Uri.tryParse(appUrl);

    return PlatformMessageCard(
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
                    finderPattern: PrettyQrSmoothSymbol(color: kPrimaryColor),
                    alignmentPatterns: PrettyQrDotsSymbol(color: kPrimaryColor),
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(LocaleKeys.download_app.tr()),
      description: Text(LocaleKeys.install_app_message.tr()),
    );
  }
}
