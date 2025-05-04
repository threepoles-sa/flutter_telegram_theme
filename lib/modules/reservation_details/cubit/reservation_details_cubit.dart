import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';

part 'reservation_details_state.dart';

class ReservationDetailsCubit extends Cubit<ReservationDetailsState> {
  final ReservationRepository _reservationRepository;

  ReservationDetailsCubit(
    this._reservationRepository, {
    required Reservation reservation,
    required User specialist,
    required User createdBy,
  }) : super(
          ReservationDetailsState(
            reservation: reservation,
            specialist: specialist,
            createdBy: createdBy,
          ),
        );

  /// Updating current [Reservation] object.
  void setReservation(Reservation reservation) =>
      emit(state.copyWith(reservation: reservation));

  /// Change the selected payment method
  void changePaymentMethod(PaymentMethod paymentMethod) {
    emit(
      state.copyWith(
        paymentMethod: paymentMethod,
        cashValue: 0,
        creditValue: 0,
      ),
    );
  }

  /// Update cash value for cash or cash/credit payment
  void updateCashValue(double value) {
    emit(state.copyWith(cashValue: value));
  }

  /// Update credit value for credit or cash/credit payment
  void updateCreditValue(double value) {
    emit(state.copyWith(creditValue: value));
  }

  /// Update payment value for single payment methods (cash or credit)
  void updatePaymentValue(double value, PaymentMethod paymentMethod) {
    if (paymentMethod.isCash) {
      emit(state.copyWith(cashValue: value, creditValue: 0));
    } else if (paymentMethod.isCredit) {
      emit(state.copyWith(creditValue: value, cashValue: 0));
    }
  }

  /// Update the reservation.
  /// Return the updated reservation if the request is successful.
  /// Return String if the request is failed.
  Future<Either<String, Reservation>> completeReservation() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final double actualPrice = state.reservation.services.getTotalPrice +
        state.reservation.servicesPackage.getTotalPrice;

    final double cash = state.cashValue;
    final double credit = state.creditValue;
    final double totalPaid = cash + credit;

    final Reservation reservation = state.reservation.copyWith(
      status: ElementStatus.completed,
      paymentMethod: state.paymentMethod,
      totalPriceCash: state.cashValue,
      totalPriceCredit: state.creditValue,
      totalPrice: actualPrice,
      paidPrice: totalPaid,
      discount: totalPaid < actualPrice ? actualPrice - totalPaid : 0,
    );

    return _reservationRepository
        .updateReservation(
          reservation: reservation,
        )
        .then(
          (Either<ApiException, Reservation> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Reservation>(l.message);
            },
            (Reservation r) async {
              // Check if the reservation is completed & there is a notification close it.
              if (r.status.isCompleted || r.status.isCanceled) {
                await AppNotificationsServices.cancelNotification(
                  r.notificationId,
                );
              }

              final Reservation newReservation = reservation.copyWith(
                id: r.id,
                status: r.status,
              );

              isClosed
                  ? null
                  : emit(
                      state.copyWith(
                        requestStatus: RequestStatus.success,
                        reservation: newReservation,
                      ),
                    );

              logger.i(
                'Reservation completed successfully: ${newReservation.toJson()}',
              );

              logger.i(
                'rrr Reservation completed successfully: ${r.toJson()}',
              );

              return Right<String, Reservation>(newReservation);
            },
          ),
        );
  }

  /// Cancel the reservation.
  ///
  Future<Either<String, Reservation>> cancelReservation() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final Reservation reservation = state.reservation;

    return _reservationRepository.cancelReservation(reservation.id).then(
          (Either<ApiException, void> value) => value.fold((ApiException l) {
            safeEmit(state.copyWith(requestStatus: RequestStatus.failure));

            return Left<String, Reservation>(l.message);
          }, (r) async {
            final Reservation updatedReservation = reservation.copyWith(
              status: ElementStatus.canceled,
            );
            safeEmit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                reservation: updatedReservation,
              ),
            );

            return Right<String, Reservation>(updatedReservation);
          }),
        );
  }
}
