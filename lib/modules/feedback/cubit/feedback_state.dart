part of 'feedback_cubit.dart';

enum FeedbackTab { features, issues }

class FeedbackState extends Equatable {
  final QueryList<AstutoPost> featurePosts;
  final QueryList<AstutoPost> issuePosts;
  final QueryList<AstutoBoard> boards;
  final RequestStatus requestStatus;
  final FeedbackTab activeTab;
  final int tabIndex;
  final int? selectedFeatureBoardId;
  final int? selectedIssueBoardId;

  const FeedbackState({
    this.featurePosts = const QueryList<AstutoPost>(data: <AstutoPost>[]),
    this.issuePosts = const QueryList<AstutoPost>(data: <AstutoPost>[]),
    this.boards = const QueryList<AstutoBoard>(data: <AstutoBoard>[]),
    this.requestStatus = RequestStatus.initial,
    this.activeTab = FeedbackTab.features,
    this.tabIndex = 0,
    this.selectedFeatureBoardId,
    this.selectedIssueBoardId,
  });

  FeedbackState copyWith({
    QueryList<AstutoPost>? featurePosts,
    QueryList<AstutoPost>? issuePosts,
    QueryList<AstutoBoard>? boards,
    RequestStatus? requestStatus,
    FeedbackTab? activeTab,
    int? tabIndex,
    int? selectedFeatureBoardId,
    int? selectedIssueBoardId,
  }) => FeedbackState(
    featurePosts: featurePosts ?? this.featurePosts,
    issuePosts: issuePosts ?? this.issuePosts,
    boards: boards ?? this.boards,
    requestStatus: requestStatus ?? this.requestStatus,
    activeTab: activeTab ?? this.activeTab,
    tabIndex: tabIndex ?? this.tabIndex,
    selectedFeatureBoardId:
        selectedFeatureBoardId ?? this.selectedFeatureBoardId,
    selectedIssueBoardId: selectedIssueBoardId ?? this.selectedIssueBoardId,
  );

  @override
  List<Object?> get props => <Object?>[
    featurePosts,
    issuePosts,
    boards,
    requestStatus,
    activeTab,
    tabIndex,
    selectedFeatureBoardId,
    selectedIssueBoardId,
  ];

  @override
  String toString() =>
      'FeedbackState{featurePosts: $featurePosts, issuePosts: $issuePosts, boards: $boards, requestStatus: $requestStatus, activeTab: $activeTab, tabIndex: $tabIndex, selectedFeatureBoardId: $selectedFeatureBoardId, selectedIssueBoardId: $selectedIssueBoardId}';
}
