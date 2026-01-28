import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ForceUpdateView extends StatelessWidget {
  const ForceUpdateView({required this.info, super.key});
  final PlayxVersionUpdateInfo info;

  @override
  Widget build(BuildContext context) => Scaffold(
      body: PopScope(
        canPop: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      RotatedBox(
                        quarterTurns: 2,
                        child: Lottie.asset(
                          AppStrings.updateLottie,
                          height: 200,
                          repeat: true,
                          frameRate: FrameRate.max,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        LocaleKeys.update_available.tr(),
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),

                      const SizedBox(height: 24),
                      Text(
                        LocaleKeys.force_update_desc.tr(),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                IndicatorButton(
                  onPressed: () => launchUrl(
                    Uri.parse(info.storeUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  isLoading: false,
                  text: LocaleKeys.update_now.tr(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}
