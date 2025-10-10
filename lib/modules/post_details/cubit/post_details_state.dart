part of 'post_details_cubit.dart';

class PostDetailsState extends Equatable {
  final FiderPost post;
  final List<FiderComment> comments;
  final RequestStatus commentsStatus;
  final RequestStatus createCommentStatus;
  final String? errorMessage;

  const PostDetailsState({
    required this.post,
    this.comments = const <FiderComment>[],
    this.commentsStatus = RequestStatus.initial,
    this.createCommentStatus = RequestStatus.initial,
    this.errorMessage,
  });

  PostDetailsState copyWith({
    FiderPost? post,
    List<FiderComment>? comments,
    RequestStatus? commentsStatus,
    RequestStatus? createCommentStatus,
    String? errorMessage,
  }) => PostDetailsState(
    post: post ?? this.post,
    comments: comments ?? this.comments,
    commentsStatus: commentsStatus ?? this.commentsStatus,
    createCommentStatus: createCommentStatus ?? this.createCommentStatus,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    post,
    comments,
    commentsStatus,
    createCommentStatus,
    errorMessage,
  ];

  @override
  String toString() =>
      'PostDetailsState{post: ${post.number}, comments: ${comments.length}, commentsStatus: $commentsStatus, createCommentStatus: $createCommentStatus}';
}
