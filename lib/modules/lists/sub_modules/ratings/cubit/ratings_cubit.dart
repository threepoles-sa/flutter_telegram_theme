import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/cubit/ratings_state.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/dummy_ratings.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

/// Manages ratings data for the three categories: salon, specialist, service.
///
/// TODO(backend): Replace [_loadDummyData] with actual repository calls when
/// the backend API is available.
class RatingsCubit extends Cubit<RatingsState> {
  RatingsCubit() : super(const RatingsState());

  Future<void> init() async {
    emit(state.copyWith(status: RequestStatus.loading));
    try {
      await _loadDummyData();
    } catch (_) {
      emit(state.copyWith(status: RequestStatus.failure));
    }
  }

  /// Simulates a network request delay then populates from dummy data.
  Future<void> _loadDummyData() async {
    // Simulate network latency
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        status: RequestStatus.success,
        salonRatings: DummyRatings.salonRatings,
        specialistRatings: DummyRatings.specialistRatings,
        serviceRatings: DummyRatings.serviceRatings,
      ),
    );
  }
}
