import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:three_poles_core_app/data.dart';

part 'campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  final CampaignRepository _repository;
  final ReportRepository _reportRepository;
  Timer? _timer;

  CampaignCubit(this._repository, this._reportRepository)
    : super(const CampaignState());

  Future<void> loadProfile() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .getProfile();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile profile) => _setProfileAndStartTimer(
        status: RequestStatus.success,
        profile: profile,
      ),
    );
    // fire stats load regardless
    unawaited(loadStats());
  }

  Future<void> updateProfile(CampaignProfile profile) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .updateProfile(profile);
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        status: RequestStatus.success,
        profile: updated,
      ),
    );
  }

  /// Cancel (disable) the campaign.
  /// Returns either an [ApiException] on failure or the updated profile on success.
  Future<Either<ApiException, CampaignProfile>> cancelCampaign() async {
    if (state.profile == null) {
      // nothing to cancel; treat as success with existing profile
      return Right<ApiException, CampaignProfile>(state.profile!);
    }
    emit(state.copyWith(cancelStatus: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .cancelCampaign();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          cancelStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        cancelStatus: RequestStatus.success,
        profile: updated,
      ),
    );
    return result;
  }

  /// Change campaign type
  Future<void> changeCampaignType(CampaignType type) async {
    if (state.profile == null) return;
    emit(state.copyWith(changeTypeStatus: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .changeCampaignType(type);
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          changeTypeStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        changeTypeStatus: RequestStatus.success,
        profile: updated,
      ),
    );
  }

  /// Subscribe to campaign (enable and set type)
  Future<void> subscribeCampaign(CampaignType type) async {
    // we reuse status for subscription toggles
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .subscribeCampaign(type);
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        status: RequestStatus.success,
        profile: updated,
      ),
    );
  }

  void _setProfileAndStartTimer({
    RequestStatus? status,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
    required CampaignProfile profile,
  }) {
    // cancel existing timer
    _timer?.cancel();

    // emit initial state with profile
    emit(
      state.copyWith(
        status: status ?? state.status,
        cancelStatus: cancelStatus ?? state.cancelStatus,
        changeTypeStatus: changeTypeStatus ?? state.changeTypeStatus,
        profile: profile,
      ),
    );

    // start countdown if remainingTime > 0
    if (profile.remainingTime.inSeconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final CampaignProfile? current = state.profile;
        if (current == null) {
          _timer?.cancel();
          return;
        }

        final Duration newRemaining =
            current.remainingTime - const Duration(seconds: 1);

        if (newRemaining.inSeconds <= 0) {
          // final update to zero and stop timer
          final CampaignProfile updated = current.copyWith(
            remainingTime: Duration.zero,
          );
          emit(state.copyWith(profile: updated));
          _timer?.cancel();
        } else {
          final CampaignProfile updated = current.copyWith(
            remainingTime: newRemaining,
          );
          emit(state.copyWith(profile: updated));
        }
      });
    }
  }

  Future<void> loadStats() async {
    emit(state.copyWith(statsStatus: RequestStatus.loading));
    final Either<ApiException, CampaignStats> result = await _reportRepository
        .getCampaignStats();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          statsStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignStats stats) => emit(
        state.copyWith(statsStatus: RequestStatus.success, stats: stats),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
