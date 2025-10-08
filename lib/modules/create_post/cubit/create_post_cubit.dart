import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'create_post_state.dart';

class CreatePostCubit extends Cubit<CreatePostState> {
  final FeedbackRepository _feedbackRepository;

  CreatePostCubit(this._feedbackRepository) : super(const CreatePostState());

  /// Update the title
  void updateTitle(String title) {
    emit(state.copyWith(title: title));
  }

  /// Update the description
  void updateDescription(String description) {
    emit(state.copyWith(description: description));
  }

  /// Toggle tag selection
  void toggleTag(String tagSlug) {
    // Enforce single selection: selecting a tag selects it exclusively;
    // tapping the selected tag unselects it.
    final String? current = state.selectedTagSlug;

    if (current == tagSlug) {
      // unselect
      emit(state.copyWith(selectedTagSlug: null));
    } else {
      emit(state.copyWith(selectedTagSlug: tagSlug));
    }
  }

  /// Create a new post
  Future<bool> createPost({
    required String title,
    required String description,
    List<String> tags = const <String>[],
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      final Either<ApiException, FiderPost> result = await _feedbackRepository
          .createPost(title: title, description: description, tags: tags);

      return result.fold(
        (ApiException error) {
          logger.e('Failed to create post: $error');
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
          return false;
        },
        (FiderPost post) {
          logger.i('Created post: ${post.number}');
          emit(state.copyWith(requestStatus: RequestStatus.success));
          return true;
        },
      );
    } catch (e) {
      logger.e('Error creating post: $e');
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  /// Reset the state
  void reset() {
    emit(const CreatePostState());
  }
}
