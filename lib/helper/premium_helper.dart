import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/benefits_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:three_poles_core_app/global.dart';

class PremiumHelper {
  static bool get isPremiumUser {
    final SubscriptionRecord? salonSubscription =
        GetIt.I<AppServices>().salon?.subscription;
    return (salonSubscription != null && !salonSubscription.isExpired);
  }

  static void wrapMethodWithPremium(
    VoidCallback original, {
    required BuildContext context,
    bool openManageDirect = false,
  }) {
    if (isPremiumUser) {
      original.call();
    } else {
      showPremiumSheet(
        context,
        canSubscribe: PermissionHelper.hasPermission(
          PermissionKey.manageSubscription,
        ),
        openManageDirect: openManageDirect,
      );
    }
  }

  /// Shows the premium feature sheet
  static Future<dynamic> showPremiumSheet(
    BuildContext context, {
    required bool canSubscribe,
    bool openManageDirect = false,
  }) => CustomBottomSheet.show(
    context,
    isScrollControlled: true,
    title: LocaleKeys.get_the_feature.tr(),
    confirmText: openManageDirect
        ? LocaleKeys.manage_subscription.tr()
        : LocaleKeys.show_more.tr(),
    onConfirm: canSubscribe
        ? (BuildContext sheetContext) async {
            // Close the sheet first
            await Navigator.of(sheetContext).maybePop();
            if (openManageDirect) {
              try {
                // Instantiate a temporary SubscriptionsCubit to run the
                // authentication + navigation flow without requiring a
                // provider to be present above the current context.
                final SubscriptionsCubit subsCubit = SubscriptionsCubit();
                try {
                  if (!context.mounted) {
                    return null;
                  }

                  await subsCubit.authenticateAndOpenSubscriptionPage(context);
                  return null;
                } finally {
                  await subsCubit.close();
                }
              } catch (error) {
                logger.e(
                  'Error opening subscription page from premium sheet',
                  error: error,
                );
              }

              // Fallback to router push if cubit not available or failed
              if (context.mounted) {
                return context.appRouter.push(const SubscriptionsRoute());
              }
            } else {
              if (context.mounted) {
                return context.appRouter.push(const SubscriptionsRoute());
              }
            }
          }
        : null,
    widget: (BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // Premium icon
        Lottie.asset(
          AppStrings.premiumLottie,
          height: 150,
          width: 150,
          repeat: false,
          frameRate: FrameRate.max,
        ),

        const SizedBox(height: 20),

        // Localized fixed description
        Text(
          LocaleKeys.premium_sheet_description.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        Expanded(
          child: BenefitsCard(
            categories: getBenefitCategories(
              languageCode: context.locale.languageCode,
            ),
          ),
        ),
      ],
    ),
  );

  static List<BenefitCategory> getBenefitCategories({
    required String languageCode,
  }) {
    try {
      final Map<String, dynamic> sourceJson =
          _tryGetRemoteBenefitsJson() ?? _fallbackBenefitsMap();
      final List<BenefitCategory> fromRc = _buildCategoriesSafe(
        sourceJson,
        languageCode,
      );
      if (fromRc.isNotEmpty) {
        return fromRc;
      }
    } catch (_) {}

    return _buildCategoriesSafe(_fallbackBenefitsMap(), languageCode);
  }

  static Map<String, dynamic> _fallbackBenefitsMap() {
    try {
      final Object? decoded = jsonDecode(_benefitsFallbackJson);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static List<BenefitCategory> _buildCategoriesSafe(
    Map<String, dynamic> source,
    String languageCode,
  ) {
    final String current = languageCode.toLowerCase();
    final Object? raw = source[current] ?? source['en'];
    if (raw is! Map<String, dynamic>) {
      return <BenefitCategory>[];
    }

    final Map<String, dynamic> perLang = raw;
    final List<BenefitCategory> categories = <BenefitCategory>[];
    perLang.forEach((String title, Object? value) {
      if (value is Map<String, dynamic>) {
        try {
          categories.add(BenefitCategory.fromMap(title, value));
        } catch (_) {}
      }
    });
    return categories;
  }

  static Map<String, dynamic>? _tryGetRemoteBenefitsJson() {
    try {
      final String value = FirebaseRemoteConfig.instance.getString(
        RemoteConfigKeys.paidPlanFeatures,
      );
      if (value.isNotEmpty) {
        final Object? decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
    } catch (_) {}
    return null;
  }

  static const String _benefitsFallbackJson = '''{
  "en": {
    "Management": {
      "benefits": [
        "Supervisor Authority for Specialists",
        "Specialist Contracts",
        "Specialist Incentives & Deductions",
        "Service Packages/Bundles Management"
      ],
      "color": "D95E3B",
      "icon": "management_icon"
    }, 
    "Payments": {
      "benefits": [
        "Send Client Invoices via WhatsApp (Automatic Sending)"
      ],
      "color": "2E8B57",
      "icon": "payments_icon"
    }, 
    "Reports & Analytics": {
      "benefits": [
        "Detailed Specialist Reports"
      ],
      "color": "3B6BD9",
      "icon": "reports_icon"
    }, 
    "Settings": {
      "benefits": [
        "Quick Account Switching"
      ],
      "color": "C94C9C",
      "icon": "settings_icon"
    }
  },
  "ar": {
    "الإدارة": {
      "benefits": [
        "صلاحيات إشرافية متقدمة وإدارة الأدوار",
        "إدارة شاملة للعقود وتتبع التوظيف",
        "تقارير مالية مفصلة وتحليلات",
        "حزم خدمات مخصصة وحزم تسعير",
        "إدارة حسابات متعددة للصالونات"
      ],
      "color": "D95E3B",
      "icon": "management_icon"
    },
    "المدفوعات": {
      "benefits": [
        "إرسال فواتير العملاء عبر واتساب (إرسال تلقائي)"
      ],
      "color": "2E8B57",
      "icon": "payments_icon"
    },
    "التقارير والتحليلات": {
      "benefits": [
        "تقارير متقدمة وتصفية تواريخ مخصصة"
      ],
      "color": "3B6BD9",
      "icon": "reports_icon"
    },
    "الإعدادات": {
      "benefits": [
        "تبديل سريع بين الحسابات"
      ],
      "color": "C94C9C",
      "icon": "settings_icon"
    }
  }
}''';
}
