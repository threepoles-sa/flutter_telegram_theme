import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../models/campaign_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

part 'campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  CampaignCubit() : super(const CampaignState());

  Future<void> loadCampaigns() async {
    emit(state.copyWith(status: RequestStatus.loading));
    try {
      // simulate network call
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final List<Campaign> fetched = <Campaign>[
        Campaign(id: '1', name: 'Black Friday'),
        Campaign(id: '2', name: 'Summer Special'),
      ];
      emit(state.copyWith(status: RequestStatus.success, campaigns: fetched));
    } catch (e) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
