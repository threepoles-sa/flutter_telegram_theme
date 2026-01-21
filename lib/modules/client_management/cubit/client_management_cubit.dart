import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'client_management_state.dart';

class ClientManagementCubit extends Cubit<ClientManagementState> {
  final ReservationRepository _reservationRepository;

  ClientManagementCubit(this._reservationRepository)
    : super(const ClientManagementState());

  Future<void> loadClients({String? name, String? phoneNumber}) async {
    if (!isClosed) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    final Either<ApiException, List<Client>> result =
        await _reservationRepository.getClients(
          name: name?.trim().isEmpty ?? true ? null : name?.trim(),
          phoneNumber: phoneNumber?.trim().isEmpty ?? true
              ? null
              : phoneNumber?.trim(),
        );

    result.fold(
      (ApiException error) {
        logger.e('Get clients error: $error');
        if (!isClosed) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        }
      },
      (List<Client> clients) {
        if (!isClosed) {
          emit(
            state.copyWith(
              clients: clients,
              requestStatus: RequestStatus.success,
            ),
          );
        }
      },
    );
  }
}
