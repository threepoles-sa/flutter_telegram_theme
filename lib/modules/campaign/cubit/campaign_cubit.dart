import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
// import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data.dart';

part 'campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  final CampaignRepository _repository;

  CampaignCubit(this._repository) : super(const CampaignState());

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
      (CampaignProfile profile) =>
          emit(state.copyWith(status: RequestStatus.success, profile: profile)),
    );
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
      (CampaignProfile updated) =>
          emit(state.copyWith(status: RequestStatus.success, profile: updated)),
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
      (CampaignProfile updated) => emit(
        state.copyWith(cancelStatus: RequestStatus.success, profile: updated),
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
      (CampaignProfile updated) => emit(
        state.copyWith(
          changeTypeStatus: RequestStatus.success,
          profile: updated,
        ),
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
      (CampaignProfile updated) =>
          emit(state.copyWith(status: RequestStatus.success, profile: updated)),
    );
  }
}
