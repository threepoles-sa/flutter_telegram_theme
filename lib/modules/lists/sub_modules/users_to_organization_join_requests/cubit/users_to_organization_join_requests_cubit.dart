import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'users_to_organization_join_requests_state.dart';

class UsersToOrganizationJoinRequestsCubit
    extends Cubit<UsersToOrganizationJoinRequestsState> {
  final SalonRepository _salonRepository;
  UsersToOrganizationJoinRequestsCubit(this._salonRepository)
    : super(const UsersToOrganizationJoinRequestsState());

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));

    try {
      final Future<Either<ApiException, List<InvitationRequest>>>
      futureInvites = _salonRepository.getUserInvitations();
      final Future<Either<ApiException, String>> futurePublicLink =
          _salonRepository.getSalonPublicInvitationUrl();

      final List<Object?> results = await Future.wait<Object?>(
        <Future<Object?>>[futureInvites, futurePublicLink],
      );

      final Either<ApiException, List<InvitationRequest>> result =
          results[0] as Either<ApiException, List<InvitationRequest>>;
      final Either<ApiException, String> publicLinkResult =
          results[1] as Either<ApiException, String>;

      emit(
        result.fold(
          (ApiException l) => state.copyWith(
            status: RequestStatus.failure,
            errorMessage: l.message,
            publicLink: publicLinkResult.fold(
              (_) => null,
              (String link) => link,
            ),
          ),
          (List<InvitationRequest> invitations) => state.copyWith(
            status: RequestStatus.success,
            invites: invitations,
            publicLink: publicLinkResult.fold(
              (_) => null,
              (String link) => link,
            ),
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

  Future<void> markCodeCopied({
    Duration duration = const Duration(seconds: 2),
  }) async {
    emit(state.copyWith(showCodeCopied: true));
    try {
      await Future<void>.delayed(duration);
    } catch (_) {}
    if (state.showCodeCopied) emit(state.copyWith(showCodeCopied: false));
  }

  void setPublicLinkBusy(bool busy) {
    if (state.isPublicLinkBusy == busy) return;
    emit(state.copyWith(isPublicLinkBusy: busy));
  }

  Future<Either<String, void>> manage({
    required String invitationId,
    required InvitationRequestResponse action,
  }) async {
    emit(state.copyWith(manageStatus: RequestStatus.loading));

    final Either<ApiException, void> result = await _salonRepository
        .manageSalonInvitation(invitationId: invitationId, action: action);

    final Either<String, void> returnResult = result.fold(
      (ApiException l) {
        emit(
          state.copyWith(
            manageStatus: RequestStatus.failure,
            manageError: l.message,
          ),
        );
        return left(l.message);
      },
      (_) {
        emit(state.copyWith(manageStatus: RequestStatus.success));
        return right(null);
      },
    );

    if (state.manageStatus == RequestStatus.success) {
      await load();
    }

    return returnResult;
  }
}
