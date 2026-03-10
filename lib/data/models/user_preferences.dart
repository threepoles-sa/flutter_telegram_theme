import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sharik_app_core/constants/app_constants.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';

part 'freezed/user_preferences.freezed.dart';
part 'user_preferences.g.dart';

@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    String? language,
    @Default(kDefaultDateTimeFormat) String dateFormat,
    @Default(kDefaultTimeFormat) String timeFormat,
    @Default(0) double extraFontSize,
    @Default(true) bool showReservationCalendarLegend,
    @Default(ServicesOrderOption.mostSelling)
    ServicesOrderOption servicesOrderOption,
    @Default(<String, int>{}) Map<String, int> serviceOrder,
    @Default(<String, int>{}) Map<String, int> servicePackageOrder,
    @Default(<String, int>{}) Map<String, int> serviceCounter,
    @Default(<String, int>{}) Map<String, int> servicePackageCounter,
    @Default(false) bool isCashierModeEnabled,
    @Default(PaymentMethod.credit) PaymentMethod defaultPaymentMethod,
    @Default(true) bool showSupportTeamCard,
    @Default(true) bool isDarkModeEnabled,

    /// Show the card that encourages users to download the app on the web version
    @Default(true) bool showDownloadAppCard,

    /// Tracks how often a route/page is visited for Home quick access ranking.
    @Default(<String, int>{}) Map<String, int> quickAccessPageFrequency,

    /// Tracks last-visit epoch milliseconds per route/page for recency boosting.
    @Default(<String, int>{}) Map<String, int> quickAccessPageLastVisitedAt,

    /// Route names the user has pinned to always appear at the top of Quick
    /// Access, in the order they were pinned.
    @Default(<String>[]) List<String> quickAccessPinnedRoutes,

    /// Route names the user has explicitly dismissed from Quick Access.
    /// Hidden routes are never shown regardless of their score.
    @Default(<String>[]) List<String> quickAccessHiddenRoutes,

    /// Maximum number of Quick Access buttons shown on the home screen.
    @Default(4) int quickAccessLimit,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}
