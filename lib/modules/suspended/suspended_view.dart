import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class SuspendedView extends StatelessWidget {
  const SuspendedView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      padding: kScaffoldPadding,
      decoration: linearGradientDecoration(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Warning image.
          Image.asset(AppStrings.warningSignImage, height: 100, width: 100),
          const SizedBox(height: 20),

          // Warning message.
          Text(
            LocaleKeys.sorry_your_account_has_been_suspended.tr(),
            style: textTheme.headlineMedium?.copyWith(color: kGrayColor500),
            textAlign: TextAlign.center,
            maxLines: 4,
          ),
          const SizedBox(height: 8),

          // Contact message.
          Text(
            LocaleKeys.please_contact_us_to_reactivate_your_account.tr(),
            style: textTheme.headlineSmall?.copyWith(color: kGrayColor500),
            textAlign: TextAlign.center,
            maxLines: 4,
          ),
          const SizedBox(height: 40),

          // Contact button.
          ElevatedButton(
            onPressed: () async => launchUrl(
              Uri.parse(AppStrings.whatsappContactUrl),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(
              LocaleKeys.contact_us.tr(),
            ),
          ),
        ],
      ),
    );
  }
}
