import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/models/fider/fider_view_option.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'feedback_state.dart';

class FeedbackCubit extends Cubit<FeedbackState> {
  final FeedbackRepository _feedbackRepository;

  FeedbackCubit(this._feedbackRepository) : super(const FeedbackState());

  Future<void> init() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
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
          await loadPosts();
        },
      );
    } catch (e) {
      logger.e('Error initializing feedback: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Load posts with filters (Fider API limit: 200 posts, no pagination support)
  Future<void> loadPosts() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      final String? tagsFilter = state.selectedTagSlugs.isNotEmpty
          ? state.selectedTagSlugs.join(',')
          : null;

      final Either<ApiException, List<FiderPost>> postsResult =
          await _feedbackRepository.getPosts(
            tags: tagsFilter,
            query: state.searchQuery.isNotEmpty ? state.searchQuery : null,
            limit: 100,
            view: state.viewOption.apiValue,
          );

      postsResult.fold(
        (ApiException error) {
          logger.e('Failed to load posts: $error');
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (List<FiderPost> posts) {
          logger.i('Loaded ${posts.length} posts');
          emit(
            state.copyWith(posts: posts, requestStatus: RequestStatus.success),
          );
        },
      );
    } catch (e) {
      logger.e('Error loading posts: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  Future<void> updateSearchQuery(String query) async {
    emit(state.copyWith(searchQuery: query));
    await loadPosts();
  }

  void toggleTagFilter(String tagSlug) {
    final List<String> currentTags = List<String>.from(state.selectedTagSlugs);

    if (currentTags.contains(tagSlug)) {
      currentTags.remove(tagSlug);
    } else {
      currentTags.add(tagSlug);
    }

    emit(state.copyWith(selectedTagSlugs: currentTags));
    // loadPosts();
  }

  /// Select a single tag (replace current selection). If [tagSlug] is null
  /// the selection will be cleared.
  void selectSingleTag(String? tagSlug) {
    final List<String> newSelection = tagSlug == null
        ? <String>[]
        : <String>[tagSlug];
    emit(state.copyWith(selectedTagSlugs: newSelection));
  }

  void updateViewOption(FiderViewOption? viewOption) {
    emit(state.copyWith(viewOption: viewOption));
    // loadPosts();
  }

  void clearFilters() {
    emit(
      state.copyWith(
        selectedTagSlugs: <String>[],
        searchQuery: '',
        viewOption: FiderViewOption.mostWanted,
      ),
    );
    // loadPosts();
  }

  Future<bool> refresh() async {
    try {
      await loadPosts();
      return state.requestStatus == RequestStatus.success;
    } catch (_) {
      return false;
    }
  }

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

  void addPostOptimistically(FiderPost post) {
    final List<FiderPost> updatedPosts = <FiderPost>[post, ...state.posts];
    emit(state.copyWith(posts: updatedPosts));
    logger.i('Added post optimistically: ${post.title}');
  }

  Future<void> refreshInBackground() async {
    try {
      final Either<ApiException, List<FiderPost>> result =
          await _feedbackRepository.getPosts(
            query: state.searchQuery.isNotEmpty ? state.searchQuery : null,
            tags: state.selectedTagSlugs.isNotEmpty
                ? state.selectedTagSlugs.join(',')
                : null,
          );

      result.fold(
        (ApiException error) {
          logger.e('Background refresh failed: $error');
        },
        (List<FiderPost> posts) {
          logger.i('Background refresh: Loaded ${posts.length} posts');
          emit(state.copyWith(posts: posts));
        },
      );
    } catch (e) {
      logger.e('Error in background refresh: $e');
    }
  }
}
