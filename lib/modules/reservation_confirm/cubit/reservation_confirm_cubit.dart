import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';

part 'reservation_confirm_state.dart';

class ReservationConfirmCubit extends Cubit<ReservationConfirmState> {
  final ReservationRepository _reservationRepository;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  ReservationConfirmCubit(this._reservationRepository)
    : super(const ReservationConfirmState());

  /// Confirm reservation
  ///
  /// params:
  /// - [Reservation] reservation.
  ///
  Future<void> createReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _reservationRepository
        .createReservation(reservation: reservation)
        .then(
          (Either<ApiException, Tuple2<Reservation, Client?>> value) =>
              value.fold(
                (ApiException l) {
                  _eventSender?.addEvent(
                    AnalyticsEvent(
                      _eventTags.confirmNewAppointmentFailure,
                      properties: <String, dynamic>{
                        'failure_reason': l.message,
                        'response_code': l.statusCode?.toString() ?? '',
                      },
                    ),
                  );
                  emit(state.copyWith(requestStatus: RequestStatus.failure));
                  context.showErrorSnackBar(message: l.message);
                },
                (Tuple2<Reservation, Client?> tuple) {
                  final Reservation r = tuple.value1;
                  _eventSender?.addEvent(
                    AnalyticsEvent(_eventTags.confirmNewAppointmentSuccessfull),
                  );
                  emit(state.copyWith(requestStatus: RequestStatus.success));
                  if (GetIt.I.isRegistered<RefreshManager>()) {
                    GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                      StaleKey.home,
                      StaleKey.reservationManagement,
                    ]);
                  }
                  context.showSuccessSnackBar(
                    message: r.status.isActive
                        ? LocaleKeys.reservation_added.tr()
                        : LocaleKeys.reservation_confirmed.tr(),
                  );
                  context.appRouter.popUntilRoot();
                },
              ),
        );
  }
}
