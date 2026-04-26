import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_model.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

class RatingsState extends Equatable {
  final RequestStatus status;
  final List<RatingModel> salonRatings;
  final List<RatingModel> specialistRatings;
  final List<RatingModel> serviceRatings;

  const RatingsState({
    this.status = RequestStatus.initial,
    this.salonRatings = const <RatingModel>[],
    this.specialistRatings = const <RatingModel>[],
    this.serviceRatings = const <RatingModel>[],
  });

  RatingsState copyWith({
    RequestStatus? status,
    List<RatingModel>? salonRatings,
    List<RatingModel>? specialistRatings,
    List<RatingModel>? serviceRatings,
  }) => RatingsState(
    status: status ?? this.status,
    salonRatings: salonRatings ?? this.salonRatings,
    specialistRatings: specialistRatings ?? this.specialistRatings,
    serviceRatings: serviceRatings ?? this.serviceRatings,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    salonRatings,
    specialistRatings,
    serviceRatings,
  ];
}
