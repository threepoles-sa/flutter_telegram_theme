import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';

/// Service for handling app quick actions (3D Touch / App Shortcuts)
///
/// This service provides quick access to:
/// - Create a new reservation
/// - Create a new purchase
class QuickActionsService {
  QuickActionsService._();

  static final QuickActionsService _instance = QuickActionsService._();
  static QuickActionsService get instance => _instance;

  final QuickActions _quickActions = const QuickActions();

  bool _initialized = false;
  String? _lastHandledAction;
  DateTime? _lastHandledAt;

  /// Quick action type identifiers
  static const String actionNewReservation = 'new_reservation';
  static const String actionNewPurchase = 'new_purchase';

  /// Initialize quick actions
  ///
  /// This should be called after the app is initialized and the user is logged in.
  /// Call this method after authentication is confirmed.
  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }

    if (_initialized == false) {
      // Listen for quick action triggers (register once)
      await _quickActions.initialize(_handleQuickAction);
    }

    if (GetIt.I.getSafe<AppServices>()?.user != null) {
      // Set up the quick actions (only when user is available)
      await _quickActions.setShortcutItems(<ShortcutItem>[
        ShortcutItem(
          type: actionNewReservation,
          localizedTitle: LocaleKeys.add_reservation.tr(),
          icon: 'ic_new_reservation_action',
        ),
        ShortcutItem(
          type: actionNewPurchase,
          localizedTitle: LocaleKeys.add_purchase.tr(),
          icon: 'ic_new_purchase_action',
        ),
      ]);
    }

    _initialized = true;
  }

  /// Handle quick action when triggered
  void _handleQuickAction(String type) {
    try {
      logger.i('Quick Action triggered: $type');

      // Debounce duplicate callbacks for the same action (short window)
      final DateTime now = DateTime.now();
      if (_lastHandledAction == type &&
          _lastHandledAt != null &&
          now.difference(_lastHandledAt!).inMilliseconds < 800) {
        logger.i('Ignoring duplicate quick action: $type');
        return;
      }

      _lastHandledAction = type;
      _lastHandledAt = now;

      switch (type) {
        case actionNewReservation:
          _navigateToNewReservation();
          break;
        case actionNewPurchase:
          _navigateToNewPurchase();
          break;
      }
    } catch (e, s) {
      logger.e('Error handling quick action', error: e, stackTrace: s);
    }
  }

  void _navigateToNewReservation() {
    globalAppRouter.push(
      NewReservationRoute(
        onReservationCreated: (Reservation value) {
          if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
            final cubit = GetIt.I<ReservationManagementCubit>();
            cubit.upsertReservation(value, refreshAfter: true);
          }
        },
      ),
    );
  }

  void _navigateToNewPurchase() {
    globalAppRouter.push(NewPurchaseRoute());
  }

  /// Clear all quick actions (call on logout)
  Future<void> clearShortcuts() async {
    if (kIsWeb) {
      return;
    }
    await _quickActions.clearShortcutItems();
  }
}
