part of 'reservation_details_cubit.dart';

class ReservationDetailsState extends Equatable {
  final RequestStatus requestStatus;
  final Reservation reservation;
  final User specialist;
  final User createdBy;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;

  const ReservationDetailsState({
    required this.reservation,
    required this.specialist,
    required this.createdBy,
    required this.services,
    required this.servicesPackages,
    this.requestStatus = RequestStatus.initial,
  });

  ReservationDetailsState copyWith({
    RequestStatus? requestStatus,
    Reservation? reservation,
    User? specialist,
    User? createdBy,
    List<Service>? services,
    List<ServicesPackage>? servicesPackages,
  }) =>
      ReservationDetailsState(
        requestStatus: requestStatus ?? this.requestStatus,
        reservation: reservation ?? this.reservation,
        specialist: specialist ?? this.specialist,
        createdBy: createdBy ?? this.createdBy,
        services: services ?? this.services,
        servicesPackages: servicesPackages ?? this.servicesPackages,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        reservation,
        specialist,
        createdBy,
        services,
        servicesPackages,
      ];
}
