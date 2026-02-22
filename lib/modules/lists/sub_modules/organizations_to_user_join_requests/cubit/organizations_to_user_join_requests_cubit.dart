import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';

part 'organizations_to_user_join_requests_state.dart';

class OrganizationsToUserJoinRequestsCubit
    extends Cubit<OrganizationsToUserJoinRequestsState> {
  final SalonRepository _salonRepository;
  final String? _userInvitationCode;

  OrganizationsToUserJoinRequestsCubit(
    this._salonRepository, {
    String? userInvitationCode,
  }) : _userInvitationCode = userInvitationCode,
       super(const OrganizationsToUserJoinRequestsState());

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));

    final Future<Either<ApiException, List<InvitationRequest>>> futureInvites =
        _salonRepository.getSalonInvitations();

    Either<ApiException, List<InvitationRequest>> invitesResult;

    try {
      invitesResult = await futureInvites;
    } catch (error) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
      return;
    }

    await invitesResult.fold(
      (ApiException l) async {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            errorMessage: l.message,
          ),
        );
      },
      (List<InvitationRequest> invitations) async {
        final List<InvitationRequest> mergedInvites =
            List<InvitationRequest>.from(invitations);

        if (_userInvitationCode.isNotBlank) {
          final Either<ApiException, InvitationRequest> invitationByCodeResult =
              await _salonRepository.getInvitationByPrivateCode(
                code: _userInvitationCode ?? '',
              );

          invitationByCodeResult.fold((_) {}, (InvitationRequest invitation) {
            final String invitationId = invitation.id ?? '';
            final bool alreadyExists = mergedInvites.any(
              (InvitationRequest item) => item.id == invitationId,
            );
            if (!alreadyExists) {
              mergedInvites.add(invitation);
            }
          });
        }

        emit(
          state.copyWith(status: RequestStatus.success, invites: mergedInvites),
        );
      },
    );
  }

  Future<void> manage({
    required String invitationId,
    required InvitationRequestResponse action,
  }) async {
    emit(state.copyWith(manageStatus: RequestStatus.loading));
    final Either<ApiException, void> result = await _salonRepository
        .manageUserInvitation(invitationId: invitationId, action: action);

    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          manageStatus: RequestStatus.failure,
          manageError: l.message,
        ),
        (_) => state.copyWith(
          manageStatus: RequestStatus.success,
          lastAction: action,
        ),
      ),
    );

    // Reload on success
    if (state.manageStatus == RequestStatus.success) {
      await load();
    }
  }
}
