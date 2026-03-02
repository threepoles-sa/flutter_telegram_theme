part of 'campaign_cubit.dart';

class CampaignState extends Equatable {
  final CampaignProfile? profile;
  final RequestStatus status;
  final RequestStatus cancelStatus;
  final RequestStatus changeTypeStatus;
  final String? errorMessage;

  const CampaignState({
    this.profile,
    this.status = RequestStatus.initial,
    this.cancelStatus = RequestStatus.initial,
    this.changeTypeStatus = RequestStatus.initial,
    this.errorMessage,
  });

  CampaignState copyWith({
    CampaignProfile? profile,
    RequestStatus? status,
    String? errorMessage,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
  }) => CampaignState(
    profile: profile ?? this.profile,
    status: status ?? this.status,
    errorMessage: errorMessage ?? this.errorMessage,
    cancelStatus: cancelStatus ?? this.cancelStatus,
    changeTypeStatus: changeTypeStatus ?? this.changeTypeStatus,
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    status,
    errorMessage,
    cancelStatus,
    changeTypeStatus,
  ];
}
