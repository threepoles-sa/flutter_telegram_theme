part of 'create_post_cubit.dart';

class CreatePostState extends Equatable {
  final String title;
  final String description;
  final String? selectedTagSlug;
  final RequestStatus requestStatus;
  final String? errorMessage;

  const CreatePostState({
    this.title = '',
    this.description = '',
    this.selectedTagSlug,
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
  });

  CreatePostState copyWith({
    String? title,
    String? description,
    String? selectedTagSlug,
    RequestStatus? requestStatus,
    String? errorMessage,
  }) => CreatePostState(
    title: title ?? this.title,
    description: description ?? this.description,
    selectedTagSlug: selectedTagSlug ?? this.selectedTagSlug,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    selectedTagSlug,
    requestStatus,
    errorMessage,
  ];

  @override
  String toString() =>
      'CreatePostState{title: $title, description: ${description.length} chars, selectedTag: ${selectedTagSlug ?? 'none'}, requestStatus: $requestStatus}';
}
