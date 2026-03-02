part of 'campaign_cubit.dart';

class CampaignState extends Equatable {
  final CampaignProfile? profile;
  final Duration? remainingTime;
  final CampaignStats? stats;
  final RequestStatus status;
  final RequestStatus cancelStatus;
  final RequestStatus changeTypeStatus;
  final RequestStatus statsStatus;
  final String? errorMessage;

  const CampaignState({
    this.profile,
    this.remainingTime,
    this.stats,
    this.status = RequestStatus.initial,
    this.cancelStatus = RequestStatus.initial,
    this.changeTypeStatus = RequestStatus.initial,
    this.statsStatus = RequestStatus.initial,
    this.errorMessage,
  });

  CampaignState copyWith({
    CampaignProfile? profile,
    RequestStatus? status,
    Duration? remainingTime,
    CampaignStats? stats,
    RequestStatus? statsStatus,
    String? errorMessage,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
  }) => CampaignState(
    profile: profile ?? this.profile,
    // prefer explicit remainingTime, otherwise derive from provided profile if any
    remainingTime:
        remainingTime ?? profile?.remainingTime ?? this.remainingTime,
    stats: stats ?? this.stats,
    status: status ?? this.status,
    statsStatus: statsStatus ?? this.statsStatus,
    errorMessage: errorMessage ?? this.errorMessage,
    cancelStatus: cancelStatus ?? this.cancelStatus,
    changeTypeStatus: changeTypeStatus ?? this.changeTypeStatus,
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    remainingTime,
    stats,
    status,
    statsStatus,
    errorMessage,
    cancelStatus,
    changeTypeStatus,
  ];
}
