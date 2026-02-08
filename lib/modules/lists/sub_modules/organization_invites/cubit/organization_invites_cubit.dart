import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';

part 'organization_invites_state.dart';

class OrganizationInvitesCubit extends Cubit<OrganizationInvitesState> {
  final SalonRepository _salonRepository;
  OrganizationInvitesCubit(this._salonRepository)
    : super(const OrganizationInvitesState());

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, List<InvitationRequest>> result =
        await _salonRepository.getSalonInvitations();
    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          status: RequestStatus.failure,
          errorMessage: l.message,
        ),
        (List<InvitationRequest> invitations) =>
            state.copyWith(status: RequestStatus.success, invites: invitations),
      ),
    );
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

    // Reload on success
    if (state.manageStatus == RequestStatus.success) {
      await load();
    }
  }
}
