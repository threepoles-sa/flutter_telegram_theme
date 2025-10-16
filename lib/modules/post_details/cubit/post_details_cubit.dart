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

  Future<bool> createComment(String content) async {
    if (state.commentsStatus == RequestStatus.loading) {
      logger.w('Cannot create comment while comments are loading');
      return false;
    }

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

          final FiderComment newComment = FiderComment(
            id: commentId,
            content: content,
            createdAt: DateTime.now(),
            user: state.post.user,
          );

          final List<FiderComment> updatedComments = <FiderComment>[
            ...state.comments,
            newComment,
          ];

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
              comments: updatedComments,
              post: updatedPost,
              createCommentStatus: RequestStatus.success,
            ),
          );

          _loadCommentsInBackground();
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

  Future<void> _loadCommentsInBackground() async {
    try {
      final Either<ApiException, List<FiderComment>> result =
          await _feedbackRepository.getComments(postNumber: state.post.number);

      result.fold(
        (ApiException error) {
          logger.e('Background refresh failed: $error');
        },
        (List<FiderComment> comments) {
          logger.i('Background refresh: Loaded ${comments.length} comments');
          emit(state.copyWith(comments: comments));
        },
      );
    } catch (e) {
      logger.e('Error in background refresh: $e');
    }
  }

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

  Future<void> refresh() async {
    await loadComments();
  }
}
