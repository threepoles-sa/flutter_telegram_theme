part of 'campaign_cubit.dart';

class CampaignState extends Equatable {
  final List<Campaign> campaigns;
  final RequestStatus status;
  final String? errorMessage;

  const CampaignState({
    this.campaigns = const <Campaign>[],
    this.status = RequestStatus.initial,
    this.errorMessage,
  });

  CampaignState copyWith({
    List<Campaign>? campaigns,
    RequestStatus? status,
    String? errorMessage,
  }) => CampaignState(
      campaigns: campaigns ?? this.campaigns,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );

  @override
  List<Object?> get props => <Object?>[campaigns, status, errorMessage];
}
