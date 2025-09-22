import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/models/invitation_model.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/repos/invitation_repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'invitation_state.dart';

class InvitationCubit extends Cubit<InvitationState> {
  final InvitationRepository _repository;
  InvitationCubit(this._repository) : super(const InvitationState());

  void load(String languageCode) {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, InvitationModel> result = _repository
        .fetchInvitationData(languageCode: languageCode);
    emit(
      result.fold(
        (ApiException l) => state.copyWith(
          status: RequestStatus.failure,
          errorMessage: l.message,
        ),
        (InvitationModel data) => state.copyWith(
          status: RequestStatus.success,
          url: data.url,
          benefits: data.benefits,
        ),
      ),
    );
  }

  Future<void> share(String url, {String? title}) async {
    if (url.isEmpty) {
      return;
    }
    await SharePlus.instance.share(
      ShareParams(title: title, uri: Uri.parse(url)),
    );
  }
}
