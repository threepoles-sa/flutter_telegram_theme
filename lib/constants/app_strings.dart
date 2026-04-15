import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/global.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';

final class AppStrings {
  AppStrings._();

  static const String appId = 'com.threepoles.sharik';
  static String get whatsappContactUrl {
    final String supportNumber = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.supportNumber,
    );

    return 'https://wa.me/${supportNumber.isNotBlank ? supportNumber : '201034065358'}';
  }

  static const String sunday = 'Sunday';
  static const String monday = 'Monday';
  static const String tuesday = 'Tuesday';
  static const String wednesday = 'Wednesday';
  static const String thursday = 'Thursday';
  static const String saturday = 'Saturday';
  static const String deviceIdKey = 'device_id';

  /// Header name for active salon id used in API requests.
  static const String xSalonIdHeader = 'X-Salon-Id';
  static const String percentage = 'percentage';
  static const String salary = 'salary';
  static const String nullValue = 'null';
  static const String perPage = 'per_page';
  static const String page = 'page';

  /*
  * Assets paths
  * */
  static String appLogo(bool isDarkMode) =>
      isDarkMode ? 'assets/images/Shareek_Dark.png' : 'assets/images/Shareek_Light.png';
  static const String shareekTitledLogo =
      'assets/images/Shareek_titled_logo.png';

  static const String personPlaceholder =
      'assets/images/person_placeholder.png';
  static const String salonPlaceholder = 'assets/images/salon_placeholder.png';
  static const String salonBlackPlaceholder =
      'assets/images/salon_black_placeholder.png';
  static const String servicePlaceholder =
      'assets/images/service_placeholder.png';
  static const String calenderImage = 'assets/images/calender.svg';
  static const String onlineShop = 'assets/images/online_shop.png';
  static const String offlineShop = 'assets/images/offline_shop.png';
  static const String crown = 'assets/images/crown.svg';
  static const String errorImage = 'assets/images/error.png';
  static const String warningImage = 'assets/images/warning.png';
  static const String warningSignImage = 'assets/images/warning-sign.png';
  static const String successImage = 'assets/images/success.png';
  static const String ownerIcon = 'assets/images/owner_icon.png';
  static const String supervisorIcon = 'assets/images/supervisor_icon.png';
  static const String specialistIcon = 'assets/images/specialist_icon.png';
  static const String contractImage = 'assets/images/contract.png';
  static const String incentivesImage = 'assets/images/incentives.png';
  static const String contractChangesImage =
      'assets/images/contract_changes.png';
  static const String emptyBoxImage = 'assets/images/empty_box.png';
  static const String doubleArrowImage = 'assets/images/double_arrow.png';
  static const String successfulAddingImage =
      'assets/images/successful-submission.svg';
  static const String fingerprintImage = 'assets/images/fingerprint.svg';
  static const String faceIdImage = 'assets/images/face_id.svg';
  static const String googleMapBGImage = 'assets/images/google_maps.png';
  static const String successLottie = 'assets/images/success_lottie.json';
  static const String newSpecialistLottie = 'assets/lottie/new_specialist.json';
  static const String errorLottie = 'assets/images/error_lottie.json';
  static const String contactlessPaymentImage =
      'assets/images/contactlesspayment-svgrepo-com.svg';
  static const String shareekPayArImage = 'assets/images/Shareek_Pay-ar.png';
  static const String shareekPayEnImage = 'assets/images/Shareek_Pay-en.png';
  static const String shareekPayArDarkImage =
      'assets/images/Shareek_Pay-ar-dark.png';
  static const String shareekPayEnDarkImage =
      'assets/images/Shareek_Pay-en-dark.png';
  static const String websiteFeatureImage = 'assets/images/website_feature.png';

  static const String premiumLottie = 'assets/lottie/premium.json';
  static const String sunLottie = 'assets/lottie/sun.json';
  static const String moonLottie = 'assets/lottie/moon.json';
  static const String warningLottie = 'assets/lottie/warning.json';
  static const String successV2Lottie = 'assets/lottie/success.json';
  static const String updateLottie = 'assets/lottie/update.json';
  static const String shareLottie = 'assets/lottie/share.json';

  // Icons
  static const String notificationsIcon =
      'assets/images/icons/notifications.svg';
  static const String calendarIcon = 'assets/images/icons/calendar.svg';
  static const String tiktokLogoIcon =
      'assets/images/icons/streamline-logos_tiktok-logo-block.svg';
  static const String eidCampaignIcon = 'assets/images/eid/eid_campaign.png';
  static const String eidCampaignBanner =
      'assets/images/eid/eid_campaign_banner.png';
  static const String eidEnabledCampaignBanner =
      'assets/images/eid/eid_enabled_campaign_banner.png';
  static const String eidCampaignPlaceholder =
      'assets/images/eid/eid_campaign_placeholder.svg';

  // Added icons
  static const String groupIcon = 'assets/images/icons/group.svg';
  static const String contactUsIcon = 'assets/images/icons/contact_us.svg';
  static const String mapBeautySalonIcon =
      'assets/images/icons/map_beauty-salon.svg';
  static const String suggestionsIcon = 'assets/images/icons/suggestions.svg';
  static const String switchIcon = 'assets/images/icons/switch_icon.svg';
  static const String termsConditionsIcon =
      'assets/images/icons/terms_conditions.svg';
  static const String carbonHazeNightIcon =
      'assets/images/icons/carbon_haze-night.svg';
  static const String rearrangeIcon =
      'assets/images/icons/rearrange-svgrepo-com.svg';

  // New icons
  static const String reportProblemIcon =
      'assets/images/icons/ic_outline-report-problem.svg';
  static const String personSupportIcon =
      'assets/images/icons/fluent_person-support-24-regular.svg';

  static const String calendarMonthOutlineIcon =
      'assets/images/icons/flowbite_calendar-month-outline.svg';
  static const String listFilledIcon =
      'assets/images/icons/fluent_list-16-filled.svg';
  static const String viewDayIcon =
      'assets/images/icons/material-symbols-light_view-day.svg';

  static const String packageReceiveIcon =
      'assets/images/icons/package-receive.svg';
  static const String peopleIcon = 'assets/images/icons/people.svg';
  static const String copyIcon = 'assets/images/icons/copy_icon.svg';
  static const String eyeIcon = 'assets/images/icons/eye_icon.svg';
  static const String sarIcon = 'assets/images/icons/sar.svg';
  static const String chatNotificationsIcon =
      'assets/images/icons/chat-notifications.svg';
  static const String giftIcon = 'assets/images/icons/noto-v1_wrapped-gift.svg';
  static const String mingCutInviteIcon =
      'assets/images/icons/mingcute_invite-line.svg';

  // Additional icons present in assets/images/icons but not previously exposed
  static const String clarityDateSolidIcon =
      'assets/images/icons/clarity_date-solid.svg';
  static const String homeFilledIcon = 'assets/images/icons/home_filled.svg';
  static const String storeOutlinedIcon =
      'assets/images/icons/store_outlined.svg';
  static const String streamlinePlumpStore2SolidIcon =
      'assets/images/icons/streamline-plump_store-2-solid.svg';
  static const String uiwDateIcon = 'assets/images/icons/uiw_date.svg';
  static const String homeOutlineIcon = 'assets/images/icons/home_outline.svg';
  static const String checklistIcon = 'assets/images/icons/checklist.svg';

  static const String adminLineIcon = 'assets/images/icons/ri_admin-line.svg';
  static const String paymentHugeIcon =
      'assets/images/icons/hugeicons_payment-02.svg';
  static const String reportOutlineIcon =
      'assets/images/icons/lsicon_report-outline.svg';
  static const String settingOutlineIcon =
      'assets/images/icons/lsicon_setting-outline.svg';

  static const String scissorsCombIcon =
      'assets/images/icons/scissors_comb.svg';
  static const String sortIcon = 'assets/images/icons/sort.svg';
  static const String walletIcon = 'assets/images/icons/wallet.svg';
  static const String groupChatIcon = 'assets/images/icons/group-chat.svg';
  static const String checklistIcons = 'assets/images/icons/checklist.svg';

  static const String shareLinkPanaImage = 'assets/images/share_link-pana.svg';
  static const String streamlineWrappedGiftIcon =
      'assets/images/streamline-emojis_wrapped-gift-2.svg';

  static const String deleteIcon = 'assets/images/icons/delete.svg';
  static const String uploadIcon = 'assets/images/icons/upload.svg';

  static const String orderIcon = 'assets/images/icons/order.svg';

  static const String almaraiFontPath =
      'assets/fonts/Almarai/Almarai-Regular.ttf';
  static const String almaraiBoldFontPath =
      'assets/fonts/Almarai/Almarai-Bold.ttf';
  static const String almaraiExtraBoldFontPath =
      'assets/fonts/Almarai/Almarai-ExtraBold.ttf';

  // DinNext font family (used in some UI elements)
  static const String dinNextRegularFontPath =
      'assets/fonts/DinNext/DinNext-REGULAR.otf';
  static const String dinNextBoldFontPath =
      'assets/fonts/DinNext/DinNext-BOLD.otf';
  static const String dinNextMediumFontPath =
      'assets/fonts/DinNext/DinNext-MEDIUM.otf';
  static const String dinNextLightFontPath =
      'assets/fonts/DinNext/DinNext-LIGHT.otf';
  static const String dinNextUltraLightFontPath =
      'assets/fonts/DinNext/DinNext-ULTRALIGHT.otf';

  /*
  * Salon settings keys
  * */
  static const String disableCustomerInfoInputKey =
      'disable_customer_info_input';
  static const String bookWithoutServiceKey = 'book_without_service';

  /*
  * Notifications strings
  * */
  static const String reservationIdKey = 'reservation_id';
  static const String routeKey = 'route';

  static const List<String> productsCategories = <String>[
    'service',
    'shampoos_and_conditioners',
    'styling_products',
    'hair_color_products',
    'hair_treatments',
    'hair_tools',
    'perming_and_straightening_products',
    'accessories',
    'specialty_products',
    'salon_equipment',
  ];

  static const List<String> servicesTypes = <String>[
    'hair_cutting',
    'hair_cutting_with_a_razor',
    'hair_cutting_with_machine',
    'hair_dry',
    'hair_trimmer',
    'cheeks_wax',
    'mustache_dye',
    'nose_patch',
    'detox_for_hair_and_scalp',
    'dye_long_hair',
    'dye_med_hair',
    'dye_short_hair',
    'face_mask',
    'face_moroccan_soap',
    'face_scrub',
    'full_beard_dye',
    'full_face_wax',
    'goatee_dye',
    'straightening_hair_with_protein',
  ];

  static const Map<String, String> arServicesType = <String, String>{
    'beard_shaving': 'حلاقة الذقن',
    'detox_for_hair_and_scalp': 'ديتوكس الشعر وفروة الرأس',
    'dye_long_hair': 'صبغة الشعر الطويل',
    'dye_med_hair': 'صبغة الشعر الوسط',
    'dye_short_hair': 'صبغة الشعر القصير',
    'face_mask': 'قناع الوجه',
    'face_moroccan_soap': 'غسول الصابون المغربي',
    'face_scrub': 'صنفرة الوجه',
    'full_beard_dye': 'صبغة الذقن',
    'full_face_wax': 'شمع الوجه',
    'goatee_dye': 'صبغة السكسوكة',
    'hair_cutting': 'حلاقة شعر',
    'hair_cutting_with_a_razor': 'حلاقة شعر موس',
    'hair_cutting_with_machine': 'حلاقة شعر ماكينة',
    'hair_dry': 'سيشوار الشعر',
    'hair_trimmer': 'تحديد الشعر',
    'mustache_dye': 'صبغة الشنب',
    'nose_patch': 'فرد الشعر بالبروتين',
    'straightening_hair_with_protein': 'تقويس الشعر بالبروتين',
  };

  static const Map<String, String> enServicesType = <String, String>{
    'beard_shaving': 'Beard shaving',
    'cheeks_wax': 'Cheeks wax',
    'detox_for_hair_and_scalp': 'Detox for hair and scalp',
    'dye_long_hair': 'Dye - Long Hair',
    'dye_med_hair': 'Dye - medium hair',
    'dye_short_hair': 'Dye - short hair',
    'face_mask': 'Face mask',
    'face_moroccan_soap': 'Face Moroccan soap',
    'face_scrub': 'Face scrub',
    'full_beard_dye': 'Full beard dye',
    'full_face_wax': 'Full face wax',
    'goatee_dye': 'Goatee dye',
    'hair_cutting': 'Hair cutting',
    'hair_cutting_with_a_razor': 'Hair cutting with a razor',
    'hair_cutting_with_machine': 'Hair cutting with machine',
    'hair_dry': 'Hair dry',
    'hair_trimmer': 'Hair trimmer',
    'mustache_dye': 'Mustache dye',
    'nose_patch': 'Nose patch',
    'straightening_hair_with_protein': 'Straightening hair with protein',
  };

  static const List<String> purchaseCategories = <String>[
    'general',
    'water',
    'electricity',
    'rent',
    'salon_supplies',
    'maintenance',
    'other_k',
  ];

  /*
  * Cache keys
  * */

  static String reservationList(String userId) => '${userId}_reservation_list';

  static String purchasesList(String userId) => '${userId}_purchases_list';

  /*
  * API
  * */
  static String tokenKey(String token) => 'Bearer $token';
  static const String salonId = 'salon_id';
  static const String userId = 'user_id';
  static const String salonName = 'salon_name';
  static const String userName = 'user_name';

  static const String noChanges = 'no_changes';

  static String get environmentDataPrefix {
    // production build should use unprefixed keys so that data remains
    // backwards-compatible and accessible after deployment.
    if (mainFlavor == Flavor.production) {
      return '';
    }
    return 'env_${flavor.name}';
  }

  static String scopedDataKey(String key) {
    final String prefix = environmentDataPrefix;
    return prefix.isEmpty ? key : '${prefix}_$key';
  }

  static String scopedPreferenceKey(String key) {
    if (key == deviceIdKey) {
      return key;
    }
    return scopedDataKey(key);
  }

  // Hive boxes names
  static String get userBoxName => scopedDataKey('userBox');
  static String get salonBoxName => scopedDataKey('salonBox');
  static String get salonSettingsBoxName => scopedDataKey('salonSettingsBox');
  static String get reservationsBoxName => scopedDataKey('reservationsBox');
  static String get clientsBoxName => scopedDataKey('clientsBox');
  static String get usersBoxName => scopedDataKey('usersBox');
  static String get servicesBoxName => scopedDataKey('servicesBox');
  static String get servicesPackagesBoxName =>
      scopedDataKey('servicesPackagesBox');
  static String get purchasesBoxName => scopedDataKey('purchasesBox');
  static String get suppliersBoxName => scopedDataKey('suppliersBox');
  static String get contractsBoxName => scopedDataKey('contractsBox');
  static String get incentivesBoxName => scopedDataKey('incentivesBox');
  static String get financialReportBoxName =>
      scopedDataKey('financialReportBoxName');
  static String get usersPurchasesBoxName =>
      scopedDataKey('usersPurchasesBoxName');
  static String get usersGeneralReportsBoxName =>
      scopedDataKey('usersGeneralReportsBoxName');
  static String get workingHoursBoxName => scopedDataKey('workingHoursBoxName');
  static String get helpCenterBoxName => scopedDataKey('helpCenterBoxName');
  static const String envManagementBoxName = 'envManagementBoxName';

  /// ModuleConfig storage box name used by `ShareekStoreDataService`
  static String get moduleConfigStorageBoxName =>
      scopedDataKey('module_config_storage');

  // Hive keys
  static const String currentUserKey = 'currentUser';
  static const String currentSalonKey = 'currentSalon';
  static const String currentSalonSettingsKey = 'currentSalonSettings';
  static const String currentReservationsKey = 'currentReservations';
  static const String currentPurchasesKey = 'currentPurchases';
  static String currentContractsKey(String userId) =>
      '${userId}_currentContracts';
  static String currentIncentivesKey(String userId) =>
      '${userId}_currentIncentives';
  static const String generalPurchasesReportKey = 'generalPurchasesReport';
  static const String generalReportKey = 'generalReport';
  static const String purchasesBarChartDataKey = 'purchasesBarChartData';
  static const String revenueBarChartDataKey = 'revenueBarChartData';

  static const String invitationUrl = 'https://onelink.to/a378a7';
  static const String subscriptionManagementUrl = 'https://shareek.app/pricing';

  // Period-aware cache key helpers
  static String periodAwareGeneralReportKey(PeriodFilter? periodFilter) {
    if (periodFilter == null) {
      return '${generalReportKey}_custom';
    }
    return '${generalReportKey}_${periodFilter.name}';
  }

  static String periodAwareGeneralPurchasesReportKey(
    PeriodFilter? periodFilter,
  ) {
    if (periodFilter == null) {
      return '${generalPurchasesReportKey}_custom';
    }
    return '${generalPurchasesReportKey}_${periodFilter.name}';
  }

  static String periodAwarePurchasesBarChartDataKey(
    PeriodFilter? periodFilter,
  ) {
    if (periodFilter == null) {
      return '${purchasesBarChartDataKey}_custom';
    }
    return '${purchasesBarChartDataKey}_${periodFilter.name}';
  }

  static String periodAwareRevenueBarChartDataKey(PeriodFilter? periodFilter) {
    if (periodFilter == null) {
      return '${revenueBarChartDataKey}_custom';
    }
    return '${revenueBarChartDataKey}_${periodFilter.name}';
  }

  static String periodAwareUsersPurchasesKey(PeriodFilter? periodFilter) {
    if (periodFilter == null) {
      return 'usersPurchases_custom';
    }
    return 'usersPurchases_${periodFilter.name}';
  }

  static String periodAwareUsersGeneralReportsKey(PeriodFilter? periodFilter) {
    if (periodFilter == null) {
      return 'usersGeneralReports_custom';
    }
    return 'usersGeneralReports_${periodFilter.name}';
  }

  /// Translates a feedback tag using remote config translations.
  /// If no translation is found, returns the original tag capitalized.
  /// [languageCode] is currently unused but can be utilized for future enhancements, such as adding support for multiple languages.
  /// The translations are expected to be in JSON format in remote config,
  /// mapping lowercase tag slugs to their translated strings.
  static String translateFeedbackTag(String tag, String languageCode) {
    final String translation = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.feedbackTagsTranslation,
    );

    if (translation.isNotEmpty) {
      try {
        final dynamic decoded = json.decode(translation);
        logger.i(
          'Decoded feedback tags translation: $decoded for tag: $tag, languageCode: $languageCode',
        );
        if (decoded is Map<String, dynamic>) {
          final dynamic translated = decoded[tag.toLowerCase()];
          if (translated is Map<String, dynamic> && translated.isNotEmpty) {
            return translated[languageCode] ?? translated.values.first;
          }
        }
      } catch (_) {
        // Ignore JSON parse error, fallback to original tag below
      }
    }
    return tag.capitalize;
  }

  static String shareekPaymentEnableUrl(
    String languageCode,
    String fullPhoneNumber,
    String salonName,
  ) {
    // Hello
    // I would like to activate Shareek Payments service.
    // Salon Name: {salonName}
    // Phone Number: {phoneNumber}
    final String rawUrl = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.shareekPaymentEnableUrl,
    );

    if (rawUrl.isEmpty) {
      return whatsappContactUrl;
    }

    try {
      final Map<String, dynamic> urls =
          jsonDecode(rawUrl) as Map<String, dynamic>;
      final String languageCodeLower = languageCode.toLowerCase();

      final String url = urls.containsKey(languageCodeLower)
          ? urls[languageCodeLower] as String
          : urls.values.first as String;

      // Replace placeholders.
      // Remote config might store placeholders either raw like {salonName}
      // or percent-encoded like %7BsalonName%7D (for usage inside query params).
      // Also, some URLs (e.g. wa.me) include a `text` query parameter containing
      // the message body where placeholders may appear. We'll try to replace
      // placeholders in both the full URL string and, if present, inside the
      // decoded `text` query parameter.

      String replaced = url
          // raw placeholders
          .replaceAll('{salonName}', Uri.encodeComponent(salonName))
          .replaceAll('{phoneNumber}', Uri.encodeComponent(fullPhoneNumber))
          // percent-encoded placeholders (both lower and upper case hex)
          .replaceAll('%7BsalonName%7D', Uri.encodeComponent(salonName))
          .replaceAll('%7BphoneNumber%7D', Uri.encodeComponent(fullPhoneNumber))
          .replaceAll('%7bsalonName%7d', Uri.encodeComponent(salonName))
          .replaceAll(
            '%7bphoneNumber%7d',
            Uri.encodeComponent(fullPhoneNumber),
          );

      try {
        // Try to parse as a URI so we can inspect and fix the `text` query
        // parameter separately (common with wa.me URLs). If parsing fails,
        // we'll return the best-effort `replaced` string above.
        final Uri parsed = Uri.parse(replaced);
        if (parsed.queryParameters.containsKey('text')) {
          final String rawText = parsed.queryParameters['text']!;
          final String decodedText = Uri.decodeComponent(rawText);

          final String replacedText = decodedText
              .replaceAll('{salonName}', salonName)
              .replaceAll('{phoneNumber}', fullPhoneNumber)
              .replaceAll('%7BsalonName%7D', salonName)
              .replaceAll('%7BphoneNumber%7D', fullPhoneNumber)
              .replaceAll('%7bsalonName%7d', salonName)
              .replaceAll('%7bphoneNumber%7d', fullPhoneNumber);

          // Re-encode the text and rebuild the uri with the updated text.
          final String encodedText = Uri.encodeComponent(replacedText);
          final Map<String, String> newQueryParameters = Map.from(
            parsed.queryParameters,
          );
          newQueryParameters['text'] = encodedText;

          final Uri rebuilt = parsed.replace(
            queryParameters: newQueryParameters,
          );
          return rebuilt.toString();
        }
      } catch (_) {
        // ignore and fall through to return replaced
      }

      return replaced;
    } catch (e) {
      return whatsappContactUrl;
    }
  }
}
