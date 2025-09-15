import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/plan_benefit_item.dart';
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
        isScrollControlled: true,
        title: LocaleKeys.get_the_feature.tr(),
        confirmText: LocaleKeys.show_more.tr(),
        onConfirm: canSubscribe
            ? (BuildContext sheetContext) {
                context.pop();
                context.pushRoute(SubscriptionsRoute());
              }
            : null,
        widget: (BuildContext context) => SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Premium icon
                Center(
                  child: Lottie.asset(
                    AppStrings.premiumLottie,
                    height: 150,
                    width: 150,
                    repeat: false,
                    frameRate: FrameRate.max,
                  ),
                ),

                const SizedBox(height: 20),

                // Feature description
                Text(
                  description,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                // Premium benefits header
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.star_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LocaleKeys.premium_benefits_header.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Premium benefits list
                ..._buildPremiumBenefitsList(context).map(
                  (Widget widget) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: widget,
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      );

  static List<Widget> _buildPremiumBenefitsList(BuildContext context) {
    List<String> benefits = <String>[];

    try {
      final String benefitsJson =
          FirebaseRemoteConfig.instance.getString('paid_plain_features');

      if (benefitsJson.isNotEmpty) {
        final Map<String, dynamic> benefitsMap = jsonDecode(benefitsJson);

        final String currentLocale = context.locale.languageCode;

        final List<dynamic>? localizedBenefits =
            benefitsMap[currentLocale] ?? benefitsMap['en'];

        if (localizedBenefits != null) {
          benefits = localizedBenefits.cast<String>();
        }
      }
    } catch (_) {}

    if (benefits.isEmpty) {
      final Map<String, List<String>> fallbackBenefits = <String, List<String>>{
        'en': <String>[
          'Advanced supervisory permissions and role management',
          'Comprehensive contract management and recruitment tracking',
          'Detailed financial reports and analytics',
          'Custom service packages and pricing bundles',
          'Multi-account management for salons',
          'Advanced reports and custom date filtering',
        ],
        'ar': <String>[
          'صلاحيات إشرافية متقدمة وإدارة الأدوار',
          'إدارة شاملة للعقود وتتبع التوظيف',
          'تقارير مالية مفصلة وتحليلات',
          'حزم خدمات مخصصة وحزم تسعير',
          'إدارة حسابات متعددة للصالونات',
          'تقارير متقدمة وتصفية تواريخ مخصصة',
        ],
      };

      final String currentLocale = context.locale.languageCode;
      benefits = fallbackBenefits[currentLocale] ?? fallbackBenefits['en']!;
    }

    return benefits
        .map(
          (String benefit) => PlanBenefitItem(benefit: benefit),
        )
        .toList();
  }
}
