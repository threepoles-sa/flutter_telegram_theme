import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/fider/fider_comment.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'post_details_state.dart';

class PostDetailsCubit extends Cubit<PostDetailsState> {
  final FeedbackRepository _feedbackRepository;

  PostDetailsCubit(this._feedbackRepository, FiderPost post)
    : super(PostDetailsState(post: post));

  /// Load comments for the post
  Future<void> loadComments() async {
    emit(state.copyWith(commentsStatus: RequestStatus.loading));

    try {
      final Either<ApiException, List<FiderComment>> result =
          await _feedbackRepository.getComments(postNumber: state.post.number);

      result.fold(
        (ApiException error) {
          logger.e('Failed to load comments: $error');
          emit(
            state.copyWith(
              commentsStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
        },
        (List<FiderComment> comments) {
          logger.i('Loaded ${comments.length} comments');
          emit(
            state.copyWith(
              comments: comments,
              commentsStatus: RequestStatus.success,
            ),
          );
        },
      );
    } catch (e) {
      logger.e('Error loading comments: $e');
      emit(
        state.copyWith(
          commentsStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Create a new comment on the post
  Future<bool> createComment(String content) async {
    emit(state.copyWith(createCommentStatus: RequestStatus.loading));

    try {
      final Either<ApiException, int> result = await _feedbackRepository
          .createComment(postNumber: state.post.number, content: content);

      return result.fold(
        (ApiException error) {
          logger.e('Failed to create comment: $error');
          emit(
            state.copyWith(
              createCommentStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
          return false;
        },
        (int commentId) {
          logger.i('Created comment: $commentId');

          // Update the post's comment count
          final FiderPost updatedPost = FiderPost(
            id: state.post.id,
            number: state.post.number,
            title: state.post.title,
            slug: state.post.slug,
            description: state.post.description,
            createdAt: state.post.createdAt,
            status: state.post.status,
            user: state.post.user,
            hasVoted: state.post.hasVoted,
            votesCount: state.post.votesCount,
            commentsCount: state.post.commentsCount + 1,
            tags: state.post.tags,
          );

          emit(
            state.copyWith(
              post: updatedPost,
              createCommentStatus: RequestStatus.success,
            ),
          );

          // Reload comments to show the new one
          loadComments();
          return true;
        },
      );
    } catch (e) {
      logger.e('Error creating comment: $e');
      emit(
        state.copyWith(
          createCommentStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  /// Toggle vote for the post
  Future<bool> toggleVote() async {
    try {
      final bool currentlyVoted = state.post.hasVoted;
      final Either<ApiException, bool> result;

      if (currentlyVoted) {
        result = await _feedbackRepository.deleteVote(state.post.number);
      } else {
        result = await _feedbackRepository.createVote(
          postNumber: state.post.number,
        );
      }

      return result.fold(
        (ApiException error) {
          logger.e('Failed to toggle vote: $error');
          return false;
        },
        (bool success) {
          if (success) {
            // Update the post's vote status
            final FiderPost updatedPost = FiderPost(
              id: state.post.id,
              number: state.post.number,
              title: state.post.title,
              slug: state.post.slug,
              description: state.post.description,
              createdAt: state.post.createdAt,
              status: state.post.status,
              user: state.post.user,
              hasVoted: !currentlyVoted,
              votesCount: currentlyVoted
                  ? (state.post.votesCount > 0 ? state.post.votesCount - 1 : 0)
                  : state.post.votesCount + 1,
              commentsCount: state.post.commentsCount,
              tags: state.post.tags,
            );

            emit(state.copyWith(post: updatedPost));
          }
          return success;
        },
      );
    } catch (e) {
      logger.e('Error toggling vote: $e');
      return false;
    }
  }

  /// Refresh the post data
  Future<void> refresh() async {
    await loadComments();
  }
}
