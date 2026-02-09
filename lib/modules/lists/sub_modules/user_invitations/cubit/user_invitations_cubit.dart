import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'user_invitations_state.dart';

class UserInvitationsCubit extends Cubit<UserInvitationsState> {
  final SalonRepository _salonRepository;
  UserInvitationsCubit(this._salonRepository)
    : super(const UserInvitationsState());

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading));

    // Start both requests concurrently; public link is best-effort and uses a short timeout.
    final Future<Either<ApiException, List<InvitationRequest>>> futureInvites =
        _salonRepository.getUserInvitations();
    final Future<Either<ApiException, String>?> futureLink = _salonRepository
        .getSalonPublicInvitationUrl();

    Either<ApiException, List<InvitationRequest>> result;
    Either<ApiException, String>? publicLinkResult;

    // Await both concurrently. If any unexpected error occurs, surface as failure.
    try {
      final List<Either<ApiException, Object>?> results = await Future.wait(
        <Future<Either<ApiException, Object>?>>[futureInvites, futureLink],
      );
      result = results[0] as Either<ApiException, List<InvitationRequest>>;
      publicLinkResult = results[1] as Either<ApiException, String>?;
    } catch (error) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
      return;
    }

    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          status: RequestStatus.failure,
          errorMessage: l.message,
          publicLink: publicLinkResult?.fold(
            (_) => null,
            (String link) => link,
          ),
        ),
        (List<InvitationRequest> invitations) => state.copyWith(
          status: RequestStatus.success,
          invites: invitations,
          publicLink: publicLinkResult?.fold(
            (_) => null,
            (String link) => link,
          ),
        ),
      ),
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
        (_) => state.copyWith(manageStatus: RequestStatus.success),
      ),
    );

    if (state.manageStatus == RequestStatus.success) {
      await load();
    }
  }

  /// Mark that the public invite code/link was copied. The UI listens to
  /// `showCodeCopied` and animates accordingly. The flag is reset after [duration].
  Future<void> markCodeCopied({
    Duration duration = const Duration(seconds: 2),
  }) async {
    emit(state.copyWith(showCodeCopied: true));
    try {
      await Future<void>.delayed(duration);
    } catch (_) {}
    // Only reset if still true (prevents overwriting if toggled again)
    if (state.showCodeCopied) {
      emit(state.copyWith(showCodeCopied: false));
    }
  }

  /// Marks the public link action as busy (used by UI to prevent duplicate presses)
  void setPublicLinkBusy(bool busy) {
    if (state.isPublicLinkBusy == busy) return;
    emit(state.copyWith(isPublicLinkBusy: busy));
  }
}
