part of 'create_post_cubit.dart';

class CreatePostState extends Equatable {
  final String title;
  final String description;
  final String? selectedTagSlug;
  final RequestStatus requestStatus;
  final String? errorMessage;
  final FiderPost? createdPost;

  const CreatePostState({
    this.title = '',
    this.description = '',
    this.selectedTagSlug,
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
    this.createdPost,
  });

  CreatePostState copyWith({
    String? title,
    String? description,
    Object? selectedTagSlug = _undefined,
    RequestStatus? requestStatus,
    String? errorMessage,
    FiderPost? createdPost,
  }) => CreatePostState(
    title: title ?? this.title,
    description: description ?? this.description,
    selectedTagSlug: selectedTagSlug == _undefined
        ? this.selectedTagSlug
        : selectedTagSlug as String?,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage ?? this.errorMessage,
    createdPost: createdPost ?? this.createdPost,
  );

  static const Object _undefined = Object();

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    selectedTagSlug,
    requestStatus,
    errorMessage,
    createdPost,
  ];

  @override
  String toString() =>
      'CreatePostState{title: $title, description: ${description.length} chars, selectedTag: ${selectedTagSlug ?? 'none'}, requestStatus: $requestStatus}';
}
