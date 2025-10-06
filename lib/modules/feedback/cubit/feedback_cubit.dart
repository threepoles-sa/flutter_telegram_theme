import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/astuto/astuto_board.dart';
import 'package:salon_template/data/models/astuto/astuto_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/data/models/astuto/astuto_vote.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'feedback_state.dart';

class FeedbackCubit extends Cubit<FeedbackState> {
  final FeedbackRepository _feedbackRepository;

  FeedbackCubit(this._feedbackRepository) : super(const FeedbackState());

  /// Initialize the cubit by loading boards and posts
  Future<void> init() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      // Load boards first
      final Either<ApiException, QueryList<AstutoBoard>> boardsResult =
          await _feedbackRepository.getBoards();

      await boardsResult.fold(
        (ApiException error) async {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (QueryList<AstutoBoard> boards) async {
          // Find feature and issue boards
          final AstutoBoard? featureBoard = boards.data
              .where(
                (AstutoBoard board) =>
                    board.slug.toLowerCase().contains('feature') ||
                    board.slug.toLowerCase().contains('request'),
              )
              .firstOrNull;

          // Set default board based on active tab
          final AstutoBoard? issueBoard = boards.data
              .where(
                (AstutoBoard board) =>
                    board.slug.toLowerCase().contains('report') ||
                    board.slug.toLowerCase().contains('bug') ||
                    board.slug.toLowerCase().contains('issue'),
              )
              .firstOrNull;

          logger.i(
            'Found ${boards.data.length} boards: '
            'Feature Board ID=${featureBoard?.id}, '
            'Issue Board ID=${issueBoard?.id}',
          );

          emit(
            state.copyWith(
              boards: boards,
              selectedFeatureBoardId: featureBoard?.id,
              selectedIssueBoardId: issueBoard?.id,
              requestStatus: RequestStatus.success,
            ),
          );

          // Load posts for both feature and issue boards so each tab
          // has initial data available (fetch in parallel when possible)
          final List<Future<void>> loadFutures = <Future<void>>[];
          if (featureBoard?.id != null) {
            loadFutures.add(
              loadPosts(tab: FeedbackTab.features, boardId: featureBoard!.id),
            );
          }
          if (issueBoard?.id != null) {
            loadFutures.add(
              loadPosts(tab: FeedbackTab.issues, boardId: issueBoard!.id),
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

  /// Load posts for a specific board
  Future<void> loadPosts({
    required FeedbackTab tab,
    required int boardId,
    int limit = 20,
    int offset = 0,
  }) async {
    // Don't set loading if we're paginating (offset > 0)
    if (offset == 0) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    try {
      final Either<ApiException, QueryList<AstutoPost>> postsResult =
          await _feedbackRepository.getPosts(
            limit: limit,
            offset: offset,
            boardId: boardId,
          );

      postsResult.fold(
        (ApiException error) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
        },
        (QueryList<AstutoPost> posts) {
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
                  featurePosts: QueryList<AstutoPost>(
                    data: <AstutoPost>[
                      ...state.featurePosts.data,
                      ...posts.data,
                    ],
                    currentPage: posts.currentPage,
                    lastPage: posts.lastPage,
                  ),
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
                  issuePosts: QueryList<AstutoPost>(
                    data: <AstutoPost>[...state.issuePosts.data, ...posts.data],
                    currentPage: posts.currentPage,
                    lastPage: posts.lastPage,
                  ),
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
    final int? boardId = tab == FeedbackTab.features
        ? state.selectedFeatureBoardId
        : state.selectedIssueBoardId;

    if (boardId == null) {
      return LocaleKeys.error_happened.tr();
    }
    await loadPosts(boardId: boardId, offset: 0, tab: tab);
    return null;
  }

  /// Load more posts for pagination
  Future<void> loadMore(FeedbackTab tab) async {
    final QueryList<AstutoPost> currentList = tab == FeedbackTab.features
        ? state.featurePosts
        : state.issuePosts;

    if (currentList.isLastPage) {
      return;
    }

    final int? boardId = tab == FeedbackTab.features
        ? state.selectedFeatureBoardId
        : state.selectedIssueBoardId;
    if (boardId == null) {
      return;
    }

    await loadPosts(
      tab: tab,
      boardId: boardId,
      offset: currentList.data.length,
    );
  }

  /// Create a vote for a post and return whether the post is now liked.
  Future<bool> createVoteForPost(int postId) async {
    final Either<ApiException, int> result = await _feedbackRepository
        .createVote(postId: postId);

    return result.fold(
      (ApiException e) {
        // failure — do not change optimistic state
        logger.w('createVote failed: ${e.toString()}');
        return false;
      },
      (int voteId) {
        // success
        logger.i('createVote succeeded id=$voteId');
        return true;
      },
    );
  }

  /// Delete a vote by id (server side). Returns true if deleted.
  Future<bool> deleteVoteById(int voteId) async {
    final Either<ApiException, int> result = await _feedbackRepository
        .deleteVote(voteId);
    return result.fold(
      (ApiException e) {
        logger.w('deleteVote failed: ${e.toString()}');
        return false;
      },
      (int id) {
        logger.i('deleteVote succeeded id=$id');
        return true;
      },
    );
  }

  /// Fetch votes for a post and return the first vote id for the current user if any.
  Future<int?> getFirstVoteIdForPost(int postId) async {
    final Either<ApiException, QueryList<AstutoVote>> votesResult =
        await _feedbackRepository.getVotes(
          postId: postId,
          limit: 50,
          offset: 0,
        );

    return votesResult.fold(
      (ApiException e) {
        logger.w('getVotes failed: ${e.toString()}');
        return null;
      },
      (QueryList<AstutoVote> votes) {
        if (votes.data.isEmpty) return null;
        return votes.data.first.id;
      },
    );
  }

  /// Unvote (delete) the first vote for a post belonging to current user, if any.
  Future<bool> unvoteByPostId(int postId) async {
    final int? voteId = await getFirstVoteIdForPost(postId);
    if (voteId == null) return false;
    return await deleteVoteById(voteId);
  }
}
