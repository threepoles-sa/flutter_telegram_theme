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

  void updateTitle(String title) {
    emit(state.copyWith(title: title));
  }

  void updateDescription(String description) {
    emit(state.copyWith(description: description));
  }

  void selectTag(String tagSlug) {
    final String? current = state.selectedTagSlug;

    if (current != tagSlug) {
      // when user selects a tag, clear any previous validation error
      emit(
        state.copyWith(selectedTagSlug: tagSlug, showTagValidationError: false),
      );
    }
  }

  /// Show validation error for missing tag selection
  void showTagValidationError() {
    if (!state.showTagValidationError) {
      emit(state.copyWith(showTagValidationError: true));
    }
  }

  /// Clear tag validation error
  void clearTagValidationError() {
    if (state.showTagValidationError) {
      emit(state.copyWith(showTagValidationError: false));
    }
  }

  /// Create post (3 steps: create → tag → fetch full data)
  Future<bool> createPost({
    required String title,
    required String description,
    List<String> tags = const <String>[],
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      final Either<ApiException, int> createResult = await _feedbackRepository
          .createPost(title: title, description: description);

      return createResult.fold(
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
        (int postNumber) async {
          logger.i('Created post #$postNumber: $title');

          if (tags.isNotEmpty) {
            logger.i('Adding ${tags.length} tag(s) to post #$postNumber');

            for (final String tagSlug in tags) {
              final Either<ApiException, bool> tagResult =
                  await _feedbackRepository.tagPost(
                    postNumber: postNumber,
                    tagSlug: tagSlug,
                  );

              tagResult.fold(
                (ApiException error) {
                  logger.e('Failed to add tag $tagSlug to post: $error');
                },
                (bool success) {
                  logger.i(
                    'Successfully tagged post #$postNumber with $tagSlug',
                  );
                },
              );
            }
          }

          logger.i('Fetching complete post data for #$postNumber');
          final Either<ApiException, FiderPost> getPostResult =
              await _feedbackRepository.getPost(postNumber);

          return getPostResult.fold(
            (ApiException error) {
              logger.e('Failed to fetch post #$postNumber: $error');
              emit(
                state.copyWith(
                  requestStatus: RequestStatus.success,
                  createdPost: null,
                ),
              );
              return true;
            },
            (FiderPost post) {
              logger.i(
                'Successfully fetched complete post data: ${post.title}',
              );
              emit(
                state.copyWith(
                  requestStatus: RequestStatus.success,
                  createdPost: post,
                ),
              );
              return true;
            },
          );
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

  void reset() {
    emit(const CreatePostState());
  }
}
