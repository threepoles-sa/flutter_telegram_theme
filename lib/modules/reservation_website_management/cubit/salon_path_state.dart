import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/reservation_website_management/models/salon_path_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

class SalonPathState extends Equatable {
  static const Object _noValue = Object();
  final SalonPath? data;
  final bool checkingAvailability;
  final bool? available;
  final String? candidate;
  final RequestStatus requestStatus;
  final String? errorMessage;
  final bool justSaved;

  const SalonPathState({
    this.data,
    this.checkingAvailability = false,
    this.available,
    this.candidate,
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
    this.justSaved = false,
  });

  SalonPathState copyWith({
    Object? data = _noValue,
    bool? checkingAvailability,
    Object? available = _noValue,
    Object? candidate = _noValue,
    RequestStatus? requestStatus,
    Object? errorMessage = _noValue,
    bool? justSaved,
  }) => SalonPathState(
    data: identical(data, _noValue) ? this.data : data as SalonPath?,
    checkingAvailability: checkingAvailability ?? this.checkingAvailability,
    available: identical(available, _noValue)
        ? this.available
        : available as bool?,
    candidate: identical(candidate, _noValue)
        ? this.candidate
        : candidate as String?,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: identical(errorMessage, _noValue)
        ? this.errorMessage
        : errorMessage as String?,
    justSaved: justSaved ?? this.justSaved,
  );

  factory SalonPathState.initial() => const SalonPathState();

  @override
  List<Object?> get props => <Object?>[
    data,
    checkingAvailability,
    available,
    candidate,
    requestStatus,
    errorMessage,
    justSaved,
  ];
}
