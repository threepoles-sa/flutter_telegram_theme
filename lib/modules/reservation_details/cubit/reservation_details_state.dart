part of 'reservation_details_cubit.dart';

class ReservationDetailsState extends Equatable {
  final RequestStatus requestStatus;
  final Reservation reservation;
  final User specialist;
  final User createdBy;
  final PaymentMethod paymentMethod;
  final double cashValue;
  final double creditValue;
  final RequestStatus generateInvoiceStatus;

  const ReservationDetailsState({
    required this.reservation,
    required this.specialist,
    required this.createdBy,
    this.requestStatus = RequestStatus.initial,
    this.paymentMethod = PaymentMethod.credit,
    this.cashValue = 0,
    this.creditValue = 0,
    this.generateInvoiceStatus = RequestStatus.initial,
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
    RequestStatus? generateInvoiceStatus,
  }) =>
      ReservationDetailsState(
        requestStatus: requestStatus ?? this.requestStatus,
        reservation: reservation ?? this.reservation,
        specialist: specialist ?? this.specialist,
        createdBy: createdBy ?? this.createdBy,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cashValue: cashValue ?? this.cashValue,
        creditValue: creditValue ?? this.creditValue,
        generateInvoiceStatus: generateInvoiceStatus ?? this.generateInvoiceStatus,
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
        generateInvoiceStatus,
      ];
}
