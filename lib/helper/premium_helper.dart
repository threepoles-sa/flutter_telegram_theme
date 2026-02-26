import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gap/gap.dart';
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
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/benefits_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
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

  static Future<dynamic> showPremiumSheet(
    BuildContext context, {
    required bool canSubscribe,
    bool openManageDirect = false,
  }) {
    bool isRequestingTrial = false;
    bool isCheckingTrialAvailability = true;
    bool isTrialAvailable = false;
    bool hasCheckedTrialAvailability = false;

    return CustomBottomSheet.show(
      context,
      isScrollControlled: true,
      title: LocaleKeys.get_the_feature.tr(),
      widget: (BuildContext context) => SizedBox(
        height: 760,
        child: StatefulBuilder(
          builder: (BuildContext sheetContext, StateSetter setState) {
            if (!hasCheckedTrialAvailability && canSubscribe) {
              hasCheckedTrialAvailability = true;
              _isTrialAvailable().then((bool available) {
                if (!sheetContext.mounted) {
                  return;
                }
                setState(() {
                  isTrialAvailable = available;
                  isCheckingTrialAvailability = false;
                });
              });
            }

            Future<void> onTrialPressed() async {
              if (isRequestingTrial) {
                return;
              }

              setState(() => isRequestingTrial = true);
              final bool success = await _requestTrial(context);
              if (sheetContext.mounted) {
                setState(() => isRequestingTrial = false);
                if (success) {
                  await Navigator.of(sheetContext).maybePop();
                }
              }
            }

            Future<void> onManagePressed() async {
              if (!canSubscribe) {
                return;
              }

              await Navigator.of(sheetContext).maybePop();
              if (!context.mounted) {
                return;
              }

              await _openSubscriptionPage(
                context,
                openManageDirect: openManageDirect,
              );
            }

            return Column(
              spacing: 20,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Lottie.asset(
                  AppStrings.premiumLottie,
                  height: 150,
                  width: 150,
                  repeat: false,
                  frameRate: FrameRate.max,
                ),

                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    children: <Widget>[
                      Text(
                        LocaleKeys.premium_benefits_title.tr(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.tertiary,
                          fontSize: 25,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(6),
                      Text(
                        LocaleKeys.premium_benefits_subtitle.tr(),
                        style: const TextStyle(fontSize: 20),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(24),
                      BenefitsCard(
                        categories: getBenefitCategories(
                          languageCode: context.locale.languageCode,
                        ),
                      ),
                    ],
                  ),
                ),

                SafeArea(
                  top: false,
                  child: isTrialAvailable
                      ? IndicatorButton(
                        onPressed: onTrialPressed,
                        isLoading: isRequestingTrial,
                        text: LocaleKeys.get_trial.tr(),
                        onLoadingText: LocaleKeys.home_trial_requesting
                            .tr(),
                      )
                      : IndicatorButton(
                          onPressed: onManagePressed,
                          isLoading: false,
                          isEnabled: canSubscribe,
                          text: LocaleKeys.manage_subscription.tr(),
                          onLoadingText: LocaleKeys.manage_subscription
                              .tr(),
                        ),
                ),
                if (isCheckingTrialAvailability) const Gap(4),
              ],
            );
          },
        ),
      ),
    );
  }

  static Future<bool> _isTrialAvailable() async {
    try {
      final AppServices appServices = GetIt.I<AppServices>();
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            userId: appServices.user?.id?.toString() ?? '0',
            salonId: appServices.salon?.id?.toString() ?? '0',
          );

      final Either<ApiException, bool> result = await repo.isTrialAvailable();
      return result.fold(
        (ApiException _) => false,
        (bool available) => available,
      );
    } catch (_) {
      return false;
    }
  }

  static Future<void> _openSubscriptionPage(
    BuildContext context, {
    required bool openManageDirect,
  }) async {
    if (openManageDirect) {
      try {
        final SubscriptionsCubit subsCubit = SubscriptionsCubit();
        try {
          if (!context.mounted) {
            return;
          }

          await subsCubit.authenticateAndOpenSubscriptionPage(context);
          return;
        } finally {
          await subsCubit.close();
        }
      } catch (error) {
        logger.e(
          'Error opening subscription page from premium sheet',
          error: error,
        );
      }

      if (context.mounted) {
        await context.appRouter.push(const SubscriptionsRoute());
      }
      return;
    }

    if (context.mounted) {
      await context.appRouter.push(const SubscriptionsRoute());
    }
  }

  static Future<bool> _requestTrial(BuildContext context) async {
    try {
      final AppServices appServices = GetIt.I<AppServices>();
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            userId: appServices.user?.id?.toString() ?? '0',
            salonId: appServices.salon?.id?.toString() ?? '0',
          );

      final Either<ApiException, void> result = await repo.requestTrial();

      return result.fold(
        (ApiException error) {
          if (context.mounted) {
            final String message = error.message.trim().isNotEmpty
                ? error.message
                : LocaleKeys.home_trial_failure_message.tr();
            CustomSnackBar.error(context, message: message);
          }
          return false;
        },
        (_) {
          if (context.mounted) {
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.home_trial_success_message.tr(),
            );
          }

          // reload app services (refresh subscription/user data) if available
          if (GetIt.I.isRegistered<AppServices>()) {
            GetIt.I<AppServices>().requestCurrentUser();
          }

          // if the lists module is initialized, refresh its data too
          if (GetIt.I.isRegistered<ListsCubit>()) {
            GetIt.I<ListsCubit>().refreshUserData();
          }

          return true;
        },
      );
    } catch (error) {
      if (context.mounted) {
        CustomSnackBar.error(context, message: LocaleKeys.request_failed.tr());
      }
      logger.e('Error requesting trial from premium sheet', error: error);
      return false;
    }
  }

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

  static const String _benefitsFallbackJson = '''
{
    "en": {
        "Management": {
            "benefits": [
                "Supervisor Authority for Specialists",
                "Specialist Contracts",
                "Specialist Incentives & Deductions",
                "Service Packages/Bundles Management",
                "Multi-Account Salon Management"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "Payments": {
            "benefits": [
                "Send Client Invoices via WhatsApp (Automatic Sending)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "Reports & Analytics": {
            "benefits": [
                "Detailed Specialist Reports",
                "Advanced Date Filters"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "Settings": {
            "benefits": [
                "Quick Account Switching"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "ar": {
        "الإدارة": {
            "benefits": [
                "صلاحيات إشرافية متقدمة",
                "إدارة شاملة للعقود وتتبع التوظيف",
                "تقارير مالية مفصلة وتحليلات",
                "حزم خدمات مخصصة وحزم تسعير",
                "إدارة حسابات متعددة للصالونات"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "المدفوعات": {
            "benefits": [
                "إرسال فواتير العملاء عبر واتساب (إرسال تلقائي)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "التقارير والتحليلات": {
            "benefits": [
                "تقارير متقدمة وتصفية تواريخ مخصصة"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "الإعدادات": {
            "benefits": [
                "تبديل سريع بين الحسابات"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "fr": {
        "Gestion": {
            "benefits": [
                "Autorité de supervision pour les spécialistes",
                "Contrats des spécialistes",
                "Primes et déductions des spécialistes",
                "Gestion des packages/offres de services",
                "Gestion multi-comptes des salons"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "Paiements": {
            "benefits": [
                "Envoyer les factures clients via WhatsApp (envoi automatique)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "Rapports & Analyses": {
            "benefits": [
                "Rapports détaillés des spécialistes",
                "Filtres de date avancés"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "Paramètres": {
            "benefits": [
                "Changement de compte rapide"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "ur": {
        "انتظام": {
            "benefits": [
                "ماہرین کے لیے سپروائزر اتھارٹی",
                "ماہرین کے معاہدے",
                "ماہرین کے مراعات اور کٹوتیاں",
                "سروس پیکجز/بنڈلز کا انتظام",
                "مالٹی اکاؤنٹ سیلون مینجمنٹ"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "ادائیگیاں": {
            "benefits": [
                "واٹس ایپ کے ذریعے کلائنٹ کو انوائس بھیجیں (خودکار بھیجنا)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "رپورٹس اور تجزیات": {
            "benefits": [
                "ماہرین کی تفصیلی رپورٹس"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "ترتیبات": {
            "benefits": [
                "فوری اکاؤنٹ سوئچنگ"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "tr": {
        "Yönetim": {
            "benefits": [
                "Uzmanlar için Süpervizör Yetkisi",
                "Uzman Sözleşmeleri",
                "Uzman Teşvikleri ve Kesintileri",
                "Hizmet Paketleri/Setlerinin Yönetimi",
                "Çoklu Hesap Salon Yönetimi"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "Ödemeler": {
            "benefits": [
                "WhatsApp Üzerinden Müşteri Faturaları Gönderme (Otomatik GöNDERIM)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "Raporlar ve Analizler": {
            "benefits": [
                "Detaylı Uzman Raporları"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "Ayarlar": {
            "benefits": [
                "Hızlı Hesap Değiştirme"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "tl": {
        "Pamamahala": {
            "benefits": [
                "Awtoridad ng Superbisor para sa mga Espesyalista",
                "Mga Kontrata ng Espesyalista",
                "Mga Insentibo at Bawas ng Espesyalista",
                "Pamamahala ng mga Service Package/Bundle",
                "Multi-Account Salon Management"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "Mga Pagbabayad": {
            "benefits": [
                "Magpadala ng mga Invoice ng Kliyente sa pamamagitan ng WhatsApp (Awtomatikong Pagpapadala)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "Mga Ulat at Pagsusuri": {
            "benefits": [
                "Mga Detalyadong Ulat ng Espesyalista"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "Mga Setting": {
            "benefits": [
                "Mabilis na Paglipat ng Account"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    },
    "ceb": {
        "Pagdumala": {
            "benefits": [
                "Awtoridad sa Superbisor alang sa mga Espesyalista",
                "Mga Kontrata sa Espesyalista",
                "Mga Insentibo ug Kaltas sa Espesyalista",
                "Pagdumala sa mga Pakete/Bundle sa Serbisyo",
                "Multi-Account Salon Management"
            ],
            "color": "FF9792",
            "icon": "ri_admin-line"
        },
        "Mga Bayad": {
            "benefits": [
                "Ipadala ang mga Invoice sa Kliyente pinaagi sa WhatsApp (Awtomatikong Pagpadala)"
            ],
            "color": "72C5BA",
            "icon": "hugeicons_payment-02"
        },
        "Mga Report ug Analitika": {
            "benefits": [
                "Detalyadong mga Report sa Espesyalista"
            ],
            "color": "529FFB",
            "icon": "lsicon_report-outline"
        },
        "Mga Setting": {
            "benefits": [
                "Dali nga Pagbalhin sa Account"
            ],
            "color": "EEABDF",
            "icon": "lsicon_setting-outline"
        }
    }
}
''';
}
