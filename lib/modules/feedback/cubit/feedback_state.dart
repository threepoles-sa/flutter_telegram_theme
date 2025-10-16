part of 'feedback_cubit.dart';

class FeedbackState extends Equatable {
  final List<FiderPost> posts;
  final List<FiderTag> tags;
  final List<String> selectedTagSlugs;
  final String searchQuery;
  final FiderViewOption viewOption;
  final RequestStatus requestStatus;

  const FeedbackState({
    this.posts = const <FiderPost>[],
    this.tags = const <FiderTag>[],
    this.selectedTagSlugs = const <String>[],
    this.searchQuery = '',
    this.viewOption = FiderViewOption.mostWanted,
    this.requestStatus = RequestStatus.initial,
  });

  FeedbackState copyWith({
    List<FiderPost>? posts,
    List<FiderTag>? tags,
    List<String>? selectedTagSlugs,
    String? searchQuery,
    FiderViewOption? viewOption,
    RequestStatus? requestStatus,
  }) => FeedbackState(
    posts: posts ?? this.posts,
    tags: tags ?? this.tags,
    selectedTagSlugs: selectedTagSlugs ?? this.selectedTagSlugs,
    searchQuery: searchQuery ?? this.searchQuery,
    viewOption: viewOption ?? this.viewOption,
    requestStatus: requestStatus ?? this.requestStatus,
  );

  @override
  List<Object?> get props => <Object?>[
    posts,
    tags,
    selectedTagSlugs,
    searchQuery,
    viewOption,
    requestStatus,
  ];

  @override
  String toString() =>
      'FeedbackState{posts: ${posts.length}, tags: ${tags.length}, selectedTagSlugs: $selectedTagSlugs, searchQuery: $searchQuery, viewOption: $viewOption, requestStatus: $requestStatus}';
}
