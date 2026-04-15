import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/app_notification/src/notification_channels.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:three_poles_core_app/global.dart';

final class NotificationController {
  /// Use this method to detect when a new notification or a schedule is created
  @pragma('vm:entry-point')
  static Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    logger.i('onNotificationCreatedMethod: $receivedNotification');
  }

  /// Use this method to detect every time that a new notification is displayed
  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    logger.i('onNotificationDisplayedMethod: $receivedNotification');
  }

  /// Use this method to detect if the user dismissed a notification
  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    logger.i('onDismissActionReceivedMethod: $receivedAction');
  }

  /// Use this method to detect when the user taps on a notification or action button
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    Map<String, String?>? payload = receivedAction.payload;
    logger.i('onActionReceivedMethod: $receivedAction\npayload: $payload');

    // If the notification is from the reservation channel, navigate to reservation edit page.
    if (receivedAction.channelKey ==
        NotificationChannels.reservationChannelKey) {
      // Check if the reservation management page is already open.
      if (globalAppRouter.navigationHistory.isRouteActive(
        ReservationManagementRoute().routeName,
      )) {
        // If the reservation management page is open, navigate to the new reservation page.
        globalAppRouter.push(
          NewReservationRoute(
            reservationId: payload?[AppStrings.reservationIdKey] ?? '',
            onReservationCreated: (Reservation reservation) {
              if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
                final cubit = GetIt.I<ReservationManagementCubit>();
                cubit.upsertReservation(reservation, refreshAfter: true);
              }
            },
          ),
        );
      } else {
        // If the reservation management page is not open, navigate to the reservation management page.
        // Register [OnInitialized] callback to navigate to the reservation management page.
        if (!GetIt.I.isRegistered<OnInitialized>()) {
          GetIt.I.registerSingleton<OnInitialized>(
            ImplementedOnInitialized(
              onInitialized: ({BuildContext? context}) =>
                  (context?.appRouter ?? globalAppRouter).push(
                    NewReservationRoute(
                      reservationId:
                          payload?[AppStrings.reservationIdKey] ?? '',
                      onReservationCreated: (Reservation reservation) {
                        if (GetIt.I
                            .isRegistered<ReservationManagementCubit>()) {
                          final cubit = GetIt.I<ReservationManagementCubit>();
                          cubit.upsertReservation(
                            reservation,
                            refreshAfter: true,
                          );
                        }
                      },
                    ),
                  ),
            ),
          );
        }
      }
    }

    // If notification payload contains a filePath, attempt to open it.
    try {
      final String? filePath = payload?['filePath'];
      if (filePath != null && filePath.isNotEmpty) {
        await OpenFilex.open(filePath);
      }
    } catch (e, s) {
      logger.e(
        'Failed to open file from notification payload',
        error: e,
        stackTrace: s,
      );
    }
  }
}
