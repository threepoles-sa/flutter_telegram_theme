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

  Future<void> share(String referralCode, {String? title}) async {
    if (referralCode.isEmpty) {
      return;
    }
    await SharePlus.instance.share(
      ShareParams(title: title, uri: Uri.parse(referralCode)),
    );
  }
}
