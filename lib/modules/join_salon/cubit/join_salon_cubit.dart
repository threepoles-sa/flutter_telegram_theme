import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'join_salon_state.dart';

class JoinSalonCubit extends Cubit<JoinSalonState> {
  final SalonRepository _salonRepository;

  JoinSalonCubit(this._salonRepository) : super(const JoinSalonState());

  /// Fetch the invitation details for the given salon code so we can preview
  /// the organisation before sending the join request.
  Future<void> loadInvitation({required String salonCode}) async {
    emit(state.copyWith(status: RequestStatus.loading));

    final Either<ApiException, InvitationRequest> result =
        await _salonRepository.getInvitationByPublicCode(code: salonCode);

    result.fold(
      (ApiException error) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (InvitationRequest invitation) => emit(
        state.copyWith(status: RequestStatus.success, invitation: invitation),
      ),
    );
  }

  /// Send the join request (accept action via the salon code).
  Future<void> sendJoinRequest({required String salonCode}) async {
    emit(state.copyWith(sendStatus: RequestStatus.loading));

    final Either<ApiException, void> result = await _salonRepository
        .sendJoinSalonRequest(
          url: salonCode,
        );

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
