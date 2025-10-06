import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
// ...existing code...
import 'package:three_poles_core_app/global.dart';

part 'feedback_state.dart';

class FeedbackCubit extends Cubit<FeedbackState> {
  final FeedbackRepository _feedbackRepository;

  FeedbackCubit(this._feedbackRepository) : super(const FeedbackState());

  /// Initialize the cubit by loading tags and posts
  Future<void> init() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      // Load tags first (tags replace boards in Fider)
      final Either<ApiException, List<FiderTag>> tagsResult =
          await _feedbackRepository.getTags();

      await tagsResult.fold(
        (ApiException error) async {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (List<FiderTag> tags) async {
          // Find feature and issue tags
          final FiderTag? featureTag = tags
              .where(
                (FiderTag t) =>
                    t.slug.toLowerCase().contains('feature') ||
                    t.slug.toLowerCase().contains('request') ||
                    t.name.toLowerCase().contains('feature'),
              )
              .firstOrNull;

          final FiderTag? issueTag = tags
              .where(
                (FiderTag t) =>
                    t.slug.toLowerCase().contains('report') ||
                    t.slug.toLowerCase().contains('bug') ||
                    t.slug.toLowerCase().contains('issue') ||
                    t.name.toLowerCase().contains('bug'),
              )
              .firstOrNull;

          logger.i(
            'Found ${tags.length} tags: '
            'Feature Tag=${featureTag?.slug}, '
            'Issue Tag=${issueTag?.slug}',
          );

          emit(
            state.copyWith(
              tags: tags,
              selectedFeatureTagSlug: featureTag?.slug,
              selectedIssueTagSlug: issueTag?.slug,
              requestStatus: RequestStatus.success,
            ),
          );

          // Load posts for both feature and issue tag filters
          final List<Future<void>> loadFutures = <Future<void>>[];
          if (featureTag?.slug != null) {
            loadFutures.add(
              loadPosts(tab: FeedbackTab.features, tagSlug: featureTag!.slug),
            );
          }
          if (issueTag?.slug != null) {
            loadFutures.add(
              loadPosts(tab: FeedbackTab.issues, tagSlug: issueTag!.slug),
            );
          }

          if (loadFutures.isNotEmpty) {
            await Future.wait(loadFutures);
          }
        },
      );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Load posts for a specific tag (Fider)
  Future<void> loadPosts({
    required FeedbackTab tab,
    required String tagSlug,
    int limit = 30,
    int offset = 0,
  }) async {
    // Don't set loading if we're paginating (offset > 0)
    if (offset == 0) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    try {
      final Either<ApiException, List<FiderPost>> postsResult =
          await _feedbackRepository.getPosts(tags: tagSlug, limit: limit);

      postsResult.fold(
        (ApiException error) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (List<FiderPost> posts) {
          // Decide which list to update based on active tab
          if (tab == FeedbackTab.features) {
            if (offset == 0) {
              emit(
                state.copyWith(
                  featurePosts: posts,
                  requestStatus: RequestStatus.success,
                ),
              );
            } else {
              emit(
                state.copyWith(
                  featurePosts: <FiderPost>[...state.featurePosts, ...posts],
                  requestStatus: RequestStatus.success,
                ),
              );
            }
          } else {
            if (offset == 0) {
              emit(
                state.copyWith(
                  issuePosts: posts,
                  requestStatus: RequestStatus.success,
                ),
              );
            } else {
              emit(
                state.copyWith(
                  issuePosts: <FiderPost>[...state.issuePosts, ...posts],
                  requestStatus: RequestStatus.success,
                ),
              );
            }
          }
        },
      );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Handle tab changed event
  void onTabChanged(int index) {
    final FeedbackTab tab = index == 0
        ? FeedbackTab.features
        : FeedbackTab.issues;
    if (state.tabIndex != index) {
      emit(state.copyWith(activeTab: tab, tabIndex: index));
    }
  }

  /// Switch between Features and Issues tabs
  Future<void> switchTab(FeedbackTab tab) async {
    emit(
      state.copyWith(
        activeTab: tab,
        // requestStatus: RequestStatus.loading,
        // featurePosts: const QueryList<AstutoPost>(data: <AstutoPost>[]),
        // issuePosts: const QueryList<AstutoPost>(data: <AstutoPost>[]),
      ),
    );

    // // Find the appropriate board for the tab
    // final AstutoBoard? targetBoard = state.boards.data
    //     .where(
    //       (AstutoBoard board) => tab == FeedbackTab.features
    //           ? board.name.toLowerCase().contains('feature') ||
    //                 board.name.toLowerCase().contains('request')
    //           : board.name.toLowerCase().contains('bug') ||
    //                 board.name.toLowerCase().contains('issue'),
    //     )
    //     .firstOrNull;

    // if (targetBoard != null) {
    //   emit(
    //     state.copyWith(
    //       selectedFeatureBoardId: tab == FeedbackTab.features
    //           ? targetBoard.id
    //           : state.selectedFeatureBoardId,
    //       selectedIssueBoardId: tab == FeedbackTab.issues
    //           ? targetBoard.id
    //           : state.selectedIssueBoardId,
    //     ),
    //   );

    //   await loadPosts(boardId: targetBoard.id, tab: tab);
    // } else {
    //   // No board found for this tab, set to success with empty data
    //   emit(state.copyWith(requestStatus: RequestStatus.success));
    // }
  }

  /// Refresh posts
  Future<String?> refresh(FeedbackTab tab) async {
    final String? tagSlug = tab == FeedbackTab.features
        ? state.selectedFeatureTagSlug
        : state.selectedIssueTagSlug;

    if (tagSlug == null) {
      return LocaleKeys.error_happened.tr();
    }
    await loadPosts(tagSlug: tagSlug, offset: 0, tab: tab);
    return null;
  }

  /// Load more posts for pagination
  Future<void> loadMore(FeedbackTab tab) async {
    final List<FiderPost> currentList = tab == FeedbackTab.features
        ? state.featurePosts
        : state.issuePosts;

    final String? tagSlug = tab == FeedbackTab.features
        ? state.selectedFeatureTagSlug
        : state.selectedIssueTagSlug;
    if (tagSlug == null) {
      return;
    }

    await loadPosts(tab: tab, tagSlug: tagSlug, offset: currentList.length);
  }

  /// Create a vote for a post using the post number
  /// Fider API: POST /api/v1/posts/{number}/votes
  Future<bool> createVoteForPost(int postNumber) async {
    final Either<ApiException, bool> result = await _feedbackRepository
        .createVote(postNumber: postNumber);

    return result.fold(
      (ApiException e) {
        logger.w('createVote failed for post #$postNumber: ${e.toString()}');
        return false;
      },
      (bool success) {
        logger.i('createVote succeeded for post #$postNumber');
        return success;
      },
    );
  }

  /// Remove vote from a post using the post number
  /// Fider API: DELETE /api/v1/posts/{number}/votes
  Future<bool> removeVoteFromPost(int postNumber) async {
    final Either<ApiException, bool> result = await _feedbackRepository
        .deleteVote(postNumber);

    return result.fold(
      (ApiException e) {
        logger.w('removeVote failed for post #$postNumber: ${e.toString()}');
        return false;
      },
      (bool success) {
        logger.i('removeVote succeeded for post #$postNumber');
        return success;
      },
    );
  }
}
