part of 'campaign_cubit.dart';

class CampaignState extends Equatable {
  final CampaignProfile? profile;
  final CampaignType? selectedType;
  final Duration? remainingTime;
  final CampaignStats? stats;
  final String? promotionalUrl;
  final XFile? thumbnail;
  final RequestStatus thumbnailStatus;
  final RequestStatus status;
  final RequestStatus cancelStatus;
  final RequestStatus changeTypeStatus;
  final RequestStatus statsStatus;
  final String? errorMessage;

  const CampaignState({
    this.profile,
    this.selectedType,
    this.remainingTime,
    this.stats,
    this.promotionalUrl,
    this.thumbnail,
    this.thumbnailStatus = RequestStatus.initial,
    this.status = RequestStatus.initial,
    this.cancelStatus = RequestStatus.initial,
    this.changeTypeStatus = RequestStatus.initial,
    this.statsStatus = RequestStatus.initial,
    this.errorMessage,
  });

  CampaignState copyWith({
    CampaignProfile? profile,
    CampaignType? selectedType,
    RequestStatus? status,
    Duration? remainingTime,
    CampaignStats? stats,
    String? promotionalUrl,
    XFile? thumbnail,
    RequestStatus? thumbnailStatus,
    RequestStatus? statsStatus,
    String? errorMessage,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
  }) => CampaignState(
    profile: profile ?? this.profile,
    selectedType: selectedType ?? this.selectedType,
    // prefer explicit remainingTime, otherwise derive from provided profile if any
    remainingTime:
        remainingTime ?? profile?.remainingTime ?? this.remainingTime,
    stats: stats ?? this.stats,
    promotionalUrl: promotionalUrl ?? this.promotionalUrl,
    thumbnail: thumbnail ?? this.thumbnail,
    thumbnailStatus: thumbnailStatus ?? this.thumbnailStatus,
    status: status ?? this.status,
    statsStatus: statsStatus ?? this.statsStatus,
    errorMessage: errorMessage ?? this.errorMessage,
    cancelStatus: cancelStatus ?? this.cancelStatus,
    changeTypeStatus: changeTypeStatus ?? this.changeTypeStatus,
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    selectedType,
    remainingTime,
    stats,
    promotionalUrl,
    thumbnail,
    thumbnailStatus,
    status,
    statsStatus,
    errorMessage,
    cancelStatus,
    changeTypeStatus,
  ];
}
