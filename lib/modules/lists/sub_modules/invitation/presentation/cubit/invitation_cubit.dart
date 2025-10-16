import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/models/invitation_model.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/repos/invitation_repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'invitation_state.dart';

class InvitationCubit extends Cubit<InvitationState> {
  final InvitationRepository _repository;
  InvitationCubit(this._repository)
    : super(
        InvitationState(
          invitationModel: InvitationModel(
            referralCode: '',
            benefits: <String>[],
            appUrl: '',
            shareMessage: '',
          ),
        ),
      );

  Future<void> load(String languageCode) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, InvitationModel> result = await _repository
        .fetchInvitationData(languageCode: languageCode);
    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          status: RequestStatus.failure,
          errorMessage: l.message,
        ),
        (InvitationModel data) => state.copyWith(
          status: RequestStatus.success,
          invitationModel: data,
        ),
      ),
    );
  }

  Future<void> shareApp({String? title}) async {
    final String appUrl = state.invitationModel.appUrl;
    final String referralCode = state.invitationModel.referralCode;
    final String shareMessage = state.invitationModel.shareMessage;

    if (referralCode.isEmpty || appUrl.isEmpty) {
      return;
    }

    // Replace placeholders with actual values
    final String message = shareMessage
        .replaceAll('{url}', appUrl)
        .replaceAll('{code}', referralCode);

    await SharePlus.instance.share(ShareParams(text: message));
  }

  Future<void> shareCode({String? title}) async {
    final String referralCode = state.invitationModel.referralCode;

    if (referralCode.isEmpty) {
      return;
    }

    await SharePlus.instance.share(ShareParams(text: referralCode));
  }
}
