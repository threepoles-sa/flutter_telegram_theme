part of 'campaign_cubit.dart';

class CampaignOrganizationBranch extends Equatable {
  const CampaignOrganizationBranch({
    required this.salon,
    this.profile,
    this.fetchStatus = RequestStatus.initial,
    this.errorMessage,
  });

  final Salon salon;
  final CampaignProfile? profile;
  final RequestStatus fetchStatus;
  final String? errorMessage;

  bool get hasCampaignProfile => profile != null;

  bool get hasLocationSelection => (salon.cityId?.isNotEmpty ?? false) &&
        (salon.districtId?.isNotEmpty ?? false);

  @override
  List<Object?> get props => <Object?>[
    salon,
    profile,
    fetchStatus,
    errorMessage,
  ];
}

class CampaignState extends Equatable {
  final CampaignProfile? profile;
  final String? selectedCategoryId;
  final Duration? remainingTime;
  final CampaignStats? stats;
  final List<Service>? availableServices;
  final List<ServicesPackage>? availableServicesPackages;
  final String? promotionalUrl;
  final XFile? thumbnail;
  final RequestStatus thumbnailStatus;
  final RequestStatus status;
  final RequestStatus cancelStatus;
  final RequestStatus changeTypeStatus;
  final RequestStatus statsStatus;
  final RequestStatus availableStatus;
  final List<AvailableCampaign>? availableCampaigns;
  final String? errorMessage;
  final CampaignMediaRequest? mediaRequest;
  final RequestStatus mediaRequestStatus;
  final RequestStatus submitMediaRequestStatus;
  final RequestStatus highlightsStatus;
  final bool requiresLocationSetup;
  final String? highlightsErrorMessage;
  final List<CampaignOrganizationBranch> organizationBranches;
  final RequestStatus organizationBranchesStatus;
  final String? organizationBranchesErrorMessage;
  final String? subscribingSalonId;

  const CampaignState({
    this.profile,
    this.selectedCategoryId,
    this.remainingTime,
    this.stats,
    this.availableServices,
    this.availableServicesPackages,
    this.promotionalUrl,
    this.thumbnail,
    this.thumbnailStatus = RequestStatus.initial,
    this.status = RequestStatus.initial,
    this.cancelStatus = RequestStatus.initial,
    this.changeTypeStatus = RequestStatus.initial,
    this.statsStatus = RequestStatus.initial,
    this.availableStatus = RequestStatus.initial,
    this.availableCampaigns,
    this.errorMessage,
    this.mediaRequest,
    this.mediaRequestStatus = RequestStatus.initial,
    this.submitMediaRequestStatus = RequestStatus.initial,
    this.highlightsStatus = RequestStatus.initial,
    this.requiresLocationSetup = false,
    this.highlightsErrorMessage,
    this.organizationBranches = const <CampaignOrganizationBranch>[],
    this.organizationBranchesStatus = RequestStatus.initial,
    this.organizationBranchesErrorMessage,
    this.subscribingSalonId,
  });

  CampaignState copyWith({
    CampaignProfile? profile,
    String? selectedCategoryId,
    RequestStatus? status,
    Duration? remainingTime,
    CampaignStats? stats,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    String? promotionalUrl,
    XFile? thumbnail,
    RequestStatus? thumbnailStatus,
    RequestStatus? statsStatus,
    RequestStatus? availableStatus,
    List<AvailableCampaign>? availableCampaigns,
    String? errorMessage,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
    CampaignMediaRequest? mediaRequest,
    bool clearMediaRequest = false,
    RequestStatus? mediaRequestStatus,
    RequestStatus? submitMediaRequestStatus,
    RequestStatus? highlightsStatus,
    bool? requiresLocationSetup,
    String? highlightsErrorMessage,
    List<CampaignOrganizationBranch>? organizationBranches,
    RequestStatus? organizationBranchesStatus,
    String? organizationBranchesErrorMessage,
    String? subscribingSalonId,
    bool clearSubscribingSalonId = false,
  }) => CampaignState(
    profile: profile ?? this.profile,
    selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    // prefer explicit remainingTime, otherwise derive from provided profile if any
    remainingTime:
        remainingTime ?? profile?.remainingTime ?? this.remainingTime,
    stats: stats ?? this.stats,
    availableServices: availableServices ?? this.availableServices,
    availableServicesPackages:
        availableServicesPackages ?? this.availableServicesPackages,
    promotionalUrl: promotionalUrl ?? this.promotionalUrl,
    thumbnail: thumbnail ?? this.thumbnail,
    thumbnailStatus: thumbnailStatus ?? this.thumbnailStatus,
    status: status ?? this.status,
    statsStatus: statsStatus ?? this.statsStatus,
    availableStatus: availableStatus ?? this.availableStatus,
    availableCampaigns: availableCampaigns ?? this.availableCampaigns,
    errorMessage: errorMessage ?? this.errorMessage,
    cancelStatus: cancelStatus ?? this.cancelStatus,
    changeTypeStatus: changeTypeStatus ?? this.changeTypeStatus,
    mediaRequest: clearMediaRequest
        ? null
        : (mediaRequest ?? this.mediaRequest),
    mediaRequestStatus: mediaRequestStatus ?? this.mediaRequestStatus,
    submitMediaRequestStatus:
        submitMediaRequestStatus ?? this.submitMediaRequestStatus,
    highlightsStatus: highlightsStatus ?? this.highlightsStatus,
    requiresLocationSetup: requiresLocationSetup ?? this.requiresLocationSetup,
    highlightsErrorMessage:
        highlightsErrorMessage ?? this.highlightsErrorMessage,
    organizationBranches: organizationBranches ?? this.organizationBranches,
    organizationBranchesStatus:
        organizationBranchesStatus ?? this.organizationBranchesStatus,
    organizationBranchesErrorMessage:
        organizationBranchesErrorMessage ??
        this.organizationBranchesErrorMessage,
    subscribingSalonId: clearSubscribingSalonId
        ? null
        : (subscribingSalonId ?? this.subscribingSalonId),
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    selectedCategoryId,
    remainingTime,
    stats,
    availableServices,
    availableServicesPackages,
    promotionalUrl,
    thumbnail,
    thumbnailStatus,
    status,
    statsStatus,
    availableStatus,
    availableCampaigns,
    errorMessage,
    cancelStatus,
    changeTypeStatus,
    mediaRequest,
    mediaRequestStatus,
    submitMediaRequestStatus,
    highlightsStatus,
    requiresLocationSetup,
    highlightsErrorMessage,
    organizationBranches,
    organizationBranchesStatus,
    organizationBranchesErrorMessage,
    subscribingSalonId,
  ];
}
