import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/models/user_preferences.dart';

/// Helpers for the Home "Quick Access" section.
///
/// Routes are ranked by a weighted score:
///   score = (visitCount × [frequencyWeightB]) + recencyBoost
///
/// [recencyBoost] decays linearly from [maxRecencyBoost] → 0 over
/// [recencyWindow].  This rewards recently-used routes even when their
/// visit count is low.
class QuickAccessHelper {
  QuickAccessHelper._();

  // ---------------------------------------------------------------------------
  // Tunable scoring constants
  // ---------------------------------------------------------------------------

  /// Weight applied to raw visit frequency.
  static const double frequencyWeightB = 1.0;

  /// Maximum bonus added for a route visited within the last few milliseconds.
  static const double maxRecencyBoost = 3.0;

  /// Duration over which the recency boost fully decays to zero.
  static const Duration recencyWindow = Duration(days: 14);

  // ---------------------------------------------------------------------------
  // Route filter lists
  // ---------------------------------------------------------------------------

  /// Routes that should never appear in Quick Access (detail screens, etc.).
  static final Set<String> _excludedRoutes = <String>{
    ReservationDetailsRoute.name,
    PurchaseDetailsRoute.name,
  };

  /// Infrastructure / shell routes that are implicitly always present and
  /// therefore not meaningful as Quick Access entries.
  static final Set<String> _infrastructureRoutes = <String>{
    BaseRoute.name,
    NavigationBarRoute.name,

    // The bottom tabs themselves are not meaningful quick-access targets
    // because they are always present in the navbar; showing them duplicates
    // the nav bar and wastes space.
    HomeRoute.name,
    ReservationManagementBaseRoute.name,
    PurchasesManagementBaseRoute.name,
    ListsRoute.name,

    IntroRoute.name,
    OnboardingRoute.name,
  };

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns true when [routeName] is eligible for Quick Access tracking.
  static bool isTrackableRoute(String routeName) {
    if (routeName.isEmpty) return false;
    if (!routeName.endsWith('Route')) return false;
    if (_excludedRoutes.contains(routeName)) return false;
    if (_infrastructureRoutes.contains(routeName)) return false;
    return true;
  }

  /// Increments the visit counter for [routeName] and records the current
  /// timestamp.  No-ops silently when dependencies are not yet registered.
  static Future<void> recordRouteVisit(String routeName) async {
    if (!isTrackableRoute(routeName) || !GetIt.I.isRegistered<AppServices>()) {
      return;
    }

    final AppServices appServices = GetIt.I<AppServices>();
    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;

    final Map<String, int> frequency = Map<String, int>.from(
      current.quickAccessPageFrequency,
    );
    final Map<String, int> lastVisitedAt = Map<String, int>.from(
      current.quickAccessPageLastVisitedAt,
    );

    frequency[routeName] = (frequency[routeName] ?? 0) + 1;
    lastVisitedAt[routeName] = DateTime.now().millisecondsSinceEpoch;

    await appServices.updateUserPreferences(
      current.copyWith(
        quickAccessPageFrequency: frequency,
        quickAccessPageLastVisitedAt: lastVisitedAt,
      ),
    );
  }

  /// Clears all stored Quick Access visit history (frequency + recency).
  ///
  /// Pinned and hidden route preferences are intentionally preserved because
  /// they reflect explicit user choices, not analytics data.  Call
  /// [unpinRoute] / [unhideRoute] separately if you also want to reset those.
  static Future<void> clearData() async {
    if (!GetIt.I.isRegistered<AppServices>()) return;

    final AppServices appServices = GetIt.I<AppServices>();
    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;

    await appServices.updateUserPreferences(
      current.copyWith(
        quickAccessPageFrequency: const <String, int>{},
        quickAccessPageLastVisitedAt: const <String, int>{},
      ),
    );
  }

  /// Pins [routeName] to always appear first in Quick Access.
  ///
  /// No-ops when the route is already pinned.
  static Future<void> pinRoute(String routeName) async {
    if (!isTrackableRoute(routeName) || !GetIt.I.isRegistered<AppServices>())
      return;

    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;
    if (current.quickAccessPinnedRoutes.contains(routeName)) return;

    await GetIt.I<AppServices>().updateUserPreferences(
      current.copyWith(
        quickAccessPinnedRoutes: <String>[
          ...current.quickAccessPinnedRoutes,
          routeName,
        ],
      ),
    );
  }

  /// Removes [routeName] from the pinned list.
  ///
  /// No-ops when the route is not currently pinned.
  static Future<void> unpinRoute(String routeName) async {
    if (!GetIt.I.isRegistered<AppServices>()) return;

    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;
    if (!current.quickAccessPinnedRoutes.contains(routeName)) return;

    await GetIt.I<AppServices>().updateUserPreferences(
      current.copyWith(
        quickAccessPinnedRoutes: current.quickAccessPinnedRoutes
            .where((r) => r != routeName)
            .toList(),
      ),
    );
  }

  /// Hides [routeName] from Quick Access permanently.
  ///
  /// The route is also unpinned automatically if it was pinned.
  /// No-ops when the route is already hidden.
  static Future<void> hideRoute(String routeName) async {
    if (!GetIt.I.isRegistered<AppServices>()) return;

    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;
    if (current.quickAccessHiddenRoutes.contains(routeName)) return;

    await GetIt.I<AppServices>().updateUserPreferences(
      current.copyWith(
        quickAccessHiddenRoutes: <String>[
          ...current.quickAccessHiddenRoutes,
          routeName,
        ],
        quickAccessPinnedRoutes: current.quickAccessPinnedRoutes
            .where((r) => r != routeName)
            .toList(),
      ),
    );
  }

  /// Removes [routeName] from the hidden list so it can appear again.
  ///
  /// No-ops when the route is not currently hidden.
  static Future<void> unhideRoute(String routeName) async {
    if (!GetIt.I.isRegistered<AppServices>()) return;

    final UserPreferences current =
        GetIt.I<UserSettingsCubit>().state.userPreferences;
    if (!current.quickAccessHiddenRoutes.contains(routeName)) return;

    await GetIt.I<AppServices>().updateUserPreferences(
      current.copyWith(
        quickAccessHiddenRoutes: current.quickAccessHiddenRoutes
            .where((r) => r != routeName)
            .toList(),
      ),
    );
  }

  /// Returns `true` when [routeName] has been pinned by the user.
  static bool isPinned(String routeName, UserPreferences preferences) =>
      preferences.quickAccessPinnedRoutes.contains(routeName);

  /// Returns `true` when [routeName] has been hidden by the user.
  static bool isHidden(String routeName, UserPreferences preferences) =>
      preferences.quickAccessHiddenRoutes.contains(routeName);

  /// Returns up to [limit] route names ranked by score, highest first.
  static List<String> topRoutes({
    required UserPreferences preferences,
    int limit = 4,
    double frequencyWeight = frequencyWeightB,
  }) {
    return rankedRoutes(
      preferences: preferences,
      limit: limit,
      frequencyWeight: frequencyWeight,
    ).map((item) => item.routeName).toList();
  }

  /// Returns up to [limit] route entries with their computed [score], sorted
  /// highest score first.  Use this when the caller needs the score itself
  /// (e.g. to attach it to a display model).
  static List<({String routeName, double score})> rankedRoutes({
    required UserPreferences preferences,
    int limit = 4,
    double frequencyWeight = frequencyWeightB,
  }) {
    final DateTime now = DateTime.now();
    final Map<String, int> frequency = preferences.quickAccessPageFrequency;
    final Map<String, int> lastVisitedAt =
        preferences.quickAccessPageLastVisitedAt;

    final Iterable<String> candidates = frequency.keys.where(isTrackableRoute);

    final List<({String routeName, double score})> ranked =
        candidates.map((String routeName) {
          final double score = _computeScore(
            freq: frequency[routeName] ?? 0,
            epochMillis: lastVisitedAt[routeName],
            now: now,
            frequencyWeight: frequencyWeight,
          );
          return (routeName: routeName, score: score);
        }).toList()..sort(
          (
            ({String routeName, double score}) a,
            ({String routeName, double score}) b,
          ) => b.score.compareTo(a.score),
        );

    return ranked.take(limit).toList();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  static double _computeScore({
    required int freq,
    required int? epochMillis,
    required DateTime now,
    required double frequencyWeight,
  }) {
    final DateTime? lastVisit = epochMillis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(epochMillis);

    return (lastVisit?.millisecondsSinceEpoch ?? 0).toDouble();
    // return (freq * frequencyWeight) +
    //     _recencyBoost(now: now, lastVisit: lastVisit);
  }

  static double _recencyBoost({
    required DateTime now,
    required DateTime? lastVisit,
  }) {
    if (lastVisit == null) return 0;

    final Duration diff = now.difference(lastVisit);
    if (diff.inMilliseconds <= 0) return maxRecencyBoost;
    if (diff >= recencyWindow) return 0;

    final double ratio =
        1 - (diff.inMilliseconds / recencyWindow.inMilliseconds);
    return maxRecencyBoost * ratio;
  }
}
