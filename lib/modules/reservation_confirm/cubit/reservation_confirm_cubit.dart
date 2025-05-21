import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'reservation_confirm_state.dart';

class ReservationConfirmCubit extends Cubit<ReservationConfirmState> {
  final ReservationRepository _reservationRepository;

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
      .createReservation(
        reservation: reservation,
      )
      .then(
        (Either<ApiException, Tuple2<Reservation, Client?>> value) => value.fold(
          (ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            context.showErrorSnackBar(message: l.message);
          },
          (Tuple2<Reservation, Client?> tuple) {
            final Reservation r = tuple.value1;
            emit(state.copyWith(requestStatus: RequestStatus.success));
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
