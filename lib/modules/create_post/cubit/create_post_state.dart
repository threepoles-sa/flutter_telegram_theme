part of 'create_post_cubit.dart';

class CreatePostState extends Equatable {
  final String title;
  final String description;
  final List<String> selectedTagSlugs;
  final RequestStatus requestStatus;
  final String? errorMessage;

  const CreatePostState({
    this.title = '',
    this.description = '',
    this.selectedTagSlugs = const <String>[],
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
  });

  CreatePostState copyWith({
    String? title,
    String? description,
    List<String>? selectedTagSlugs,
    RequestStatus? requestStatus,
    String? errorMessage,
  }) => CreatePostState(
    title: title ?? this.title,
    description: description ?? this.description,
    selectedTagSlugs: selectedTagSlugs ?? this.selectedTagSlugs,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    selectedTagSlugs,
    requestStatus,
    errorMessage,
  ];

  @override
  String toString() =>
      'CreatePostState{title: $title, description: ${description.length} chars, selectedTags: ${selectedTagSlugs.length}, requestStatus: $requestStatus}';
}
