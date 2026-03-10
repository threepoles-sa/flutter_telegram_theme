// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    _UserPreferences(
      language: json['language'] as String?,
      dateFormat: json['dateFormat'] as String? ?? kDefaultDateTimeFormat,
      timeFormat: json['timeFormat'] as String? ?? kDefaultTimeFormat,
      extraFontSize: (json['extraFontSize'] as num?)?.toDouble() ?? 0,
      showReservationCalendarLegend:
          json['showReservationCalendarLegend'] as bool? ?? true,
      servicesOrderOption:
          $enumDecodeNullable(
            _$ServicesOrderOptionEnumMap,
            json['servicesOrderOption'],
          ) ??
          ServicesOrderOption.mostSelling,
      serviceOrder:
          (json['serviceOrder'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      servicePackageOrder:
          (json['servicePackageOrder'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      serviceCounter:
          (json['serviceCounter'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      servicePackageCounter:
          (json['servicePackageCounter'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      isCashierModeEnabled: json['isCashierModeEnabled'] as bool? ?? false,
      defaultPaymentMethod:
          $enumDecodeNullable(
            _$PaymentMethodEnumMap,
            json['defaultPaymentMethod'],
          ) ??
          PaymentMethod.credit,
      showSupportTeamCard: json['showSupportTeamCard'] as bool? ?? true,
      isDarkModeEnabled: json['isDarkModeEnabled'] as bool? ?? true,
      showDownloadAppCard: json['showDownloadAppCard'] as bool? ?? true,
      quickAccessPageFrequency:
          (json['quickAccessPageFrequency'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      quickAccessPageLastVisitedAt:
          (json['quickAccessPageLastVisitedAt'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      quickAccessPinnedRoutes:
          (json['quickAccessPinnedRoutes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      quickAccessHiddenRoutes:
          (json['quickAccessHiddenRoutes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      quickAccessLimit: (json['quickAccessLimit'] as num?)?.toInt() ?? 4,
    );

Map<String, dynamic> _$UserPreferencesToJson(_UserPreferences instance) =>
    <String, dynamic>{
      'language': instance.language,
      'dateFormat': instance.dateFormat,
      'timeFormat': instance.timeFormat,
      'extraFontSize': instance.extraFontSize,
      'showReservationCalendarLegend': instance.showReservationCalendarLegend,
      'servicesOrderOption':
          _$ServicesOrderOptionEnumMap[instance.servicesOrderOption]!,
      'serviceOrder': instance.serviceOrder,
      'servicePackageOrder': instance.servicePackageOrder,
      'serviceCounter': instance.serviceCounter,
      'servicePackageCounter': instance.servicePackageCounter,
      'isCashierModeEnabled': instance.isCashierModeEnabled,
      'defaultPaymentMethod':
          _$PaymentMethodEnumMap[instance.defaultPaymentMethod]!,
      'showSupportTeamCard': instance.showSupportTeamCard,
      'isDarkModeEnabled': instance.isDarkModeEnabled,
      'showDownloadAppCard': instance.showDownloadAppCard,
      'quickAccessPageFrequency': instance.quickAccessPageFrequency,
      'quickAccessPageLastVisitedAt': instance.quickAccessPageLastVisitedAt,
      'quickAccessPinnedRoutes': instance.quickAccessPinnedRoutes,
      'quickAccessHiddenRoutes': instance.quickAccessHiddenRoutes,
      'quickAccessLimit': instance.quickAccessLimit,
    };

const _$ServicesOrderOptionEnumMap = {
  ServicesOrderOption.mostSelling: 'mostSelling',
  ServicesOrderOption.custom: 'custom',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.credit: 'credit',
  PaymentMethod.cash: 'cash',
  PaymentMethod.cash_and_credit: 'cash_and_credit',
};
