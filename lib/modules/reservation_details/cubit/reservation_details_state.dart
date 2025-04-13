part of 'reservation_details_cubit.dart';

class ReservationDetailsState extends Equatable {
  final RequestStatus requestStatus;
  final Reservation reservation;
  final User specialist;
  final User createdBy;
  final PaymentMethod paymentMethod;
  final double cashValue;
  final double creditValue;

  const ReservationDetailsState({
    required this.reservation,
    required this.specialist,
    required this.createdBy,
    this.requestStatus = RequestStatus.initial,
    this.paymentMethod = PaymentMethod.credit,
    this.cashValue = 0,
    this.creditValue = 0,
  });

  ReservationDetailsState copyWith({
    RequestStatus? requestStatus,
    Reservation? reservation,
    User? specialist,
    User? createdBy,
    List<Service>? services,
    List<ServicesPackage>? servicesPackages,
    PaymentMethod? paymentMethod,
    double? cashValue,
    double? creditValue,
  }) =>
      ReservationDetailsState(
        requestStatus: requestStatus ?? this.requestStatus,
        reservation: reservation ?? this.reservation,
        specialist: specialist ?? this.specialist,
        createdBy: createdBy ?? this.createdBy,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cashValue: cashValue ?? this.cashValue,
        creditValue: creditValue ?? this.creditValue,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        reservation,
        specialist,
        createdBy,
        paymentMethod,
        cashValue,
        creditValue,
      ];
}
