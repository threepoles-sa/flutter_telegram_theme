import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'join_salon_state.dart';

class JoinSalonCubit extends Cubit<JoinSalonState> {
  final String _salonCode;
  final SalonRepository _salonRepository;

  JoinSalonCubit(this._salonRepository, this._salonCode)
    : super(const JoinSalonState());

  /// Fetch the invitation details for the given salon code so we can preview
  /// the organisation before sending the join request.
  Future<void> loadInvitation() async {
    emit(state.copyWith(status: RequestStatus.loading));

    final Either<ApiException, Salon> result = await _salonRepository
        .getSalonByPublicCode(code: _salonCode);

    result.fold(
      (ApiException error) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (Salon salon) =>
          emit(state.copyWith(status: RequestStatus.success, salon: salon)),
    );
  }

  /// Send the join request (accept action via the salon code).
  Future<void> sendJoinRequest() async {
    emit(state.copyWith(sendStatus: RequestStatus.loading));

    final Either<ApiException, void> result = await _salonRepository
        .sendJoinSalonRequest(url: _salonCode);

    result.fold(
      (ApiException error) => emit(
        state.copyWith(
          sendStatus: RequestStatus.failure,
          sendErrorMessage: error.message,
        ),
      ),
      (_) => emit(state.copyWith(sendStatus: RequestStatus.success)),
    );
  }
}
