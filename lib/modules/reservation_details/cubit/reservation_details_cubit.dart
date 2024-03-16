import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';

part 'reservation_details_state.dart';

class ReservationDetailsCubit extends Cubit<ReservationDetailsState> {
  ReservationDetailsCubit({
    required Reservation reservation,
    required User specialist,
    required User createdBy,
    required List<Service> services,
    required List<ServicesPackage> servicesPackages,
  }) : super(
          ReservationDetailsState(
            reservation: reservation,
            specialist: specialist,
            createdBy: createdBy,
            services: services,
            servicesPackages: servicesPackages,
          ),
        );
}
