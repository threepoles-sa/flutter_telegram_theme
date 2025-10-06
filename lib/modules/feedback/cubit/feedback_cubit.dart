import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'feedback_state.dart';

class FeedbackCubit extends Cubit<FeedbackState> {
  final FeedbackRepository _feedbackRepository;

  FeedbackCubit(this._feedbackRepository) : super(const FeedbackState());

  /// Initialize the cubit by loading tags and posts
  Future<void> init() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      // Load tags first
      final Either<ApiException, List<FiderTag>> tagsResult =
          await _feedbackRepository.getTags();

      await tagsResult.fold(
        (ApiException error) async {
          logger.e('Failed to load tags: $error');
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (List<FiderTag> tags) async {
          logger.i('Loaded ${tags.length} tags');

          emit(
            state.copyWith(tags: tags, requestStatus: RequestStatus.success),
          );

          // Load all posts initially
          await loadPosts();
        },
      );
    } catch (e) {
      logger.e('Error initializing feedback: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Load posts with optional filters
  Future<void> loadPosts({bool append = false, int limit = 30}) async {
    if (!append) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    try {
      // Build tag filter string
      final String? tagsFilter = state.selectedTagSlugs.isNotEmpty
          ? state.selectedTagSlugs.join(',')
          : null;

      final Either<ApiException, List<FiderPost>> postsResult =
          await _feedbackRepository.getPosts(
            tags: tagsFilter,
            query: state.searchQuery.isNotEmpty ? state.searchQuery : null,
            limit: limit,
            view: 'recent',
          );

      postsResult.fold(
        (ApiException error) {
          logger.e('Failed to load posts: $error');
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (List<FiderPost> posts) {
          logger.i('Loaded ${posts.length} posts');

          if (append) {
            emit(
              state.copyWith(
                posts: <FiderPost>[...state.posts, ...posts],
                requestStatus: RequestStatus.success,
                hasMorePosts: posts.length >= limit,
              ),
            );
          } else {
            emit(
              state.copyWith(
                posts: posts,
                requestStatus: RequestStatus.success,
                hasMorePosts: posts.length >= limit,
              ),
            );
          }
        },
      );
    } catch (e) {
      logger.e('Error loading posts: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Update search query and reload posts
  Future<void> updateSearchQuery(String query) async {
    emit(state.copyWith(searchQuery: query));
    await loadPosts();
  }

  /// Toggle tag filter
  void toggleTagFilter(String tagSlug) {
    final List<String> currentTags = List<String>.from(state.selectedTagSlugs);

    if (currentTags.contains(tagSlug)) {
      currentTags.remove(tagSlug);
    } else {
      currentTags.add(tagSlug);
    }

    emit(state.copyWith(selectedTagSlugs: currentTags));
    loadPosts();
  }

  /// Clear all filters
  void clearFilters() {
    emit(state.copyWith(selectedTagSlugs: <String>[], searchQuery: ''));
    loadPosts();
  }

  /// Refresh posts
  /// Returns `true` when refresh succeeded, `false` otherwise.
  Future<bool> refresh() async {
    try {
      await loadPosts();
      return state.requestStatus == RequestStatus.success;
    } catch (_) {
      return false;
    }
  }

  /// Load more posts (pagination)
  /// Returns `true` when loading more succeeded, `false` otherwise.
  Future<bool> loadMore() async {
    if (state.hasMorePosts && state.requestStatus != RequestStatus.loading) {
      await loadPosts(append: true);
      return state.requestStatus == RequestStatus.success;
    }

    // If no more posts, indicate no-op as successful but no-more
    return true;
  }

  /// Create a vote for a post
  Future<bool> createVoteForPost(int postNumber) async {
    try {
      final Either<ApiException, bool> result = await _feedbackRepository
          .createVote(postNumber: postNumber);

      return result.fold(
        (ApiException error) {
          logger.e('Failed to create vote: $error');
          return false;
        },
        (bool success) {
          if (success) {
            // Update the post in the local state
            final List<FiderPost> updatedPosts = state.posts.map((FiderPost p) {
              if (p.number == postNumber) {
                return FiderPost(
                  id: p.id,
                  number: p.number,
                  title: p.title,
                  slug: p.slug,
                  description: p.description,
                  createdAt: p.createdAt,
                  status: p.status,
                  user: p.user,
                  hasVoted: true,
                  votesCount: p.votesCount + 1,
                  commentsCount: p.commentsCount,
                  tags: p.tags,
                );
              }
              return p;
            }).toList();

            emit(state.copyWith(posts: updatedPosts));
          }
          return success;
        },
      );
    } catch (e) {
      logger.e('Error creating vote: $e');
      return false;
    }
  }

  /// Remove a vote from a post
  Future<bool> removeVoteFromPost(int postNumber) async {
    try {
      final Either<ApiException, bool> result = await _feedbackRepository
          .deleteVote(postNumber);

      return result.fold(
        (ApiException error) {
          logger.e('Failed to remove vote: $error');
          return false;
        },
        (bool success) {
          if (success) {
            // Update the post in the local state
            final List<FiderPost> updatedPosts = state.posts.map((FiderPost p) {
              if (p.number == postNumber) {
                return FiderPost(
                  id: p.id,
                  number: p.number,
                  title: p.title,
                  slug: p.slug,
                  description: p.description,
                  createdAt: p.createdAt,
                  status: p.status,
                  user: p.user,
                  hasVoted: false,
                  votesCount: p.votesCount > 0 ? p.votesCount - 1 : 0,
                  commentsCount: p.commentsCount,
                  tags: p.tags,
                );
              }
              return p;
            }).toList();

            emit(state.copyWith(posts: updatedPosts));
          }
          return success;
        },
      );
    } catch (e) {
      logger.e('Error removing vote: $e');
      return false;
    }
  }
}
