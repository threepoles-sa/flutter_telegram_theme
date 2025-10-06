part of 'feedback_cubit.dart';

enum FeedbackTab { features, issues }

class FeedbackState extends Equatable {
  final List<FiderPost> featurePosts;
  final List<FiderPost> issuePosts;
  final List<FiderTag> tags;
  final RequestStatus requestStatus;
  final FeedbackTab activeTab;
  final int tabIndex;
  final String? selectedFeatureTagSlug;
  final String? selectedIssueTagSlug;

  const FeedbackState({
    this.featurePosts = const <FiderPost>[],
    this.issuePosts = const <FiderPost>[],
    this.tags = const <FiderTag>[],
    this.requestStatus = RequestStatus.initial,
    this.activeTab = FeedbackTab.features,
    this.tabIndex = 0,
    this.selectedFeatureTagSlug,
    this.selectedIssueTagSlug,
  });

  FeedbackState copyWith({
    List<FiderPost>? featurePosts,
    List<FiderPost>? issuePosts,
    List<FiderTag>? tags,
    RequestStatus? requestStatus,
    FeedbackTab? activeTab,
    int? tabIndex,
    String? selectedFeatureTagSlug,
    String? selectedIssueTagSlug,
  }) => FeedbackState(
    featurePosts: featurePosts ?? this.featurePosts,
    issuePosts: issuePosts ?? this.issuePosts,
    tags: tags ?? this.tags,
    requestStatus: requestStatus ?? this.requestStatus,
    activeTab: activeTab ?? this.activeTab,
    tabIndex: tabIndex ?? this.tabIndex,
    selectedFeatureTagSlug:
        selectedFeatureTagSlug ?? this.selectedFeatureTagSlug,
    selectedIssueTagSlug: selectedIssueTagSlug ?? this.selectedIssueTagSlug,
  );

  @override
  List<Object?> get props => <Object?>[
    featurePosts,
    issuePosts,
    tags,
    requestStatus,
    activeTab,
    tabIndex,
    selectedFeatureTagSlug,
    selectedIssueTagSlug,
  ];

  @override
  String toString() =>
      'FeedbackState{featurePosts: $featurePosts, issuePosts: $issuePosts, tags: $tags, requestStatus: $requestStatus, activeTab: $activeTab, tabIndex: $tabIndex, selectedFeatureTagSlug: $selectedFeatureTagSlug, selectedIssueTagSlug: $selectedIssueTagSlug}';
}
