import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'users_to_organization_join_requests_state.dart';

class UsersToOrganizationJoinRequestsCubit extends Cubit<UsersToOrganizationJoinRequestsState> {
  final SalonRepository _salonRepository;
  UsersToOrganizationJoinRequestsCubit(this._salonRepository)
    : super(const UsersToOrganizationJoinRequestsState());

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));

    try {
      final Either<ApiException, List<InvitationRequest>> result =
          await _salonRepository.getUserInvitations();

      emit(
        result.fold(
          (ApiException l) => state.copyWith(
            status: RequestStatus.failure,
            errorMessage: l.message,
          ),
          (List<InvitationRequest> invitations) => state.copyWith(
            status: RequestStatus.success,
            invites: invitations,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> manage({
    required String invitationId,
    required InvitationRequestResponse action,
  }) async {
    emit(state.copyWith(manageStatus: RequestStatus.loading));
    final Either<ApiException, void> result = await _salonRepository
        .manageSalonInvitation(invitationId: invitationId, action: action);

    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          manageStatus: RequestStatus.failure,
          manageError: l.message,
        ),
        (_) => state.copyWith(manageStatus: RequestStatus.success),
      ),
    );

    if (state.manageStatus == RequestStatus.success) {
      await load();
    }
  }
}
