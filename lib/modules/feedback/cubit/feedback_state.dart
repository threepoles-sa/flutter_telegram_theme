part of 'feedback_cubit.dart';

class FeedbackState extends Equatable {
  final List<FiderPost> posts;
  final List<FiderTag> tags;
  final List<String> selectedTagSlugs;
  final String searchQuery;
  final RequestStatus requestStatus;
  final bool hasMorePosts;

  const FeedbackState({
    this.posts = const <FiderPost>[],
    this.tags = const <FiderTag>[],
    this.selectedTagSlugs = const <String>[],
    this.searchQuery = '',
    this.requestStatus = RequestStatus.initial,
    this.hasMorePosts = true,
  });

  FeedbackState copyWith({
    List<FiderPost>? posts,
    List<FiderTag>? tags,
    List<String>? selectedTagSlugs,
    String? searchQuery,
    RequestStatus? requestStatus,
    bool? hasMorePosts,
  }) => FeedbackState(
    posts: posts ?? this.posts,
    tags: tags ?? this.tags,
    selectedTagSlugs: selectedTagSlugs ?? this.selectedTagSlugs,
    searchQuery: searchQuery ?? this.searchQuery,
    requestStatus: requestStatus ?? this.requestStatus,
    hasMorePosts: hasMorePosts ?? this.hasMorePosts,
  );

  @override
  List<Object?> get props => <Object?>[
    posts,
    tags,
    selectedTagSlugs,
    searchQuery,
    requestStatus,
    hasMorePosts,
  ];

  @override
  String toString() =>
      'FeedbackState{posts: ${posts.length}, tags: ${tags.length}, selectedTagSlugs: $selectedTagSlugs, searchQuery: $searchQuery, requestStatus: $requestStatus, hasMorePosts: $hasMorePosts}';
}
