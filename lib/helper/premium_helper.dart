import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';

class PremiumHelper {
  static bool get isPremiumUser {
    final SubscriptionRecord? salonSubscription =
        GetIt.I<AppServices>().salon?.subscription;
    return !(salonSubscription != null && !salonSubscription.isExpired);
  }

  static void wrapMethodWithPremium(
    VoidCallback original, {
    required BuildContext context,
    required String description,
  }) {
    if (isPremiumUser) {
      original.call();
    } else {
      showPremiumSheet(
        context,
        description: description,
        canSubscribe: GetIt.I<AppServices>().user?.role.isAdmin ?? false,
      );
    }
  }

  /// Shows the premium feature sheet
  static Future<dynamic> showPremiumSheet(
    BuildContext context, {
    required String description,
    required bool canSubscribe,
  }) =>
      CustomBottomSheet.show(
        context,
        isScrollControlled: false,
        title: LocaleKeys.premium_feature.tr(),
        confirmText: LocaleKeys.manage_subscription.tr(),
        onConfirm: canSubscribe
            ? (BuildContext sheetContext) {
                context.pop();
                context.pushRoute(SubscriptionsRoute());
              }
            : null,
        widget: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Premium icon
            Center(
              child: Lottie.asset(
                AppStrings.premiumLottie,
                height: 150,
                width: 150,
                repeat: true,
                frameRate: FrameRate.max,
              ),
            ),

            const SizedBox(height: 24),

            // Feature title
            Text(
              description,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: kBlackColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      );
}
