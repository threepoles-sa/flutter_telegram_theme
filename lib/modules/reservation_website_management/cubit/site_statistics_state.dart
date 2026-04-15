import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/reports/site_statistics_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

class SiteStatisticsState extends Equatable {
  static const Object _sentinel = Object();

  final SiteStatistics? statistics;
  final RequestStatus requestStatus;
  final String? errorMessage;

  const SiteStatisticsState({
    this.statistics,
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
  });

  SiteStatisticsState copyWith({
    Object? statistics = _sentinel,
    RequestStatus? requestStatus,
    Object? errorMessage = _sentinel,
  }) => SiteStatisticsState(
    statistics: identical(statistics, _sentinel)
        ? this.statistics
        : statistics as SiteStatistics?,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: identical(errorMessage, _sentinel)
        ? this.errorMessage
        : errorMessage as String?,
  );

  factory SiteStatisticsState.initial() => const SiteStatisticsState();

  @override
  List<Object?> get props => <Object?>[statistics, requestStatus, errorMessage];
}
