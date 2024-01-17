import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';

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
  Future<void> confirmReservation(
    Reservation reservation,
  ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _reservationRepository.bookAppointment(reservation).then(
          (Either<ApiException, int> value) => value.fold(
            (ApiException l) =>
                emit(state.copyWith(requestStatus: RequestStatus.failure)),
            (int r) =>
                emit(state.copyWith(requestStatus: RequestStatus.success)),
          ),
        );
  }
}
