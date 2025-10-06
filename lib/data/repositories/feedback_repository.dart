import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/astuto/astuto_board.dart';
import 'package:salon_template/data/models/astuto/astuto_comment.dart';
import 'package:salon_template/data/models/astuto/astuto_post.dart';
import 'package:salon_template/data/models/astuto/astuto_post_status.dart';
import 'package:salon_template/data/models/astuto/astuto_user.dart';
import 'package:salon_template/data/models/astuto/astuto_vote.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

/// Repository for integrating with the Astuto feedback API
/// Documentation: https://docs.astuto.io/api/
///
/// This repository provides complete integration with Astuto's REST API
/// for managing feedback posts, comments, votes, boards, and users.
///
/// Rate limits: 100 requests per 5 minutes (per API key and IP)
///
/// Example usage:
/// ```dart
/// final repository = FeedbackRepository(
///   apiBaseHelper: apiBaseHelper,
///   baseUrl: 'https://feedback.yourcompany.com',
///   apiKey: 'your-api-key-here',
/// );
///
/// // Get all posts
/// final postsResult = await repository.getPosts(limit: 20);
/// postsResult.fold(
///   (error) => print('Error: $error'),
///   (posts) => print('Found ${posts.length} posts'),
/// );
/// ```
class FeedbackRepository {
  final String _baseUrl;
  final String _apiKey;
  final String _userId;
  final String _username;
  final String _clientEmail;
  int? _astutoUserId;

  static const String _apiVersion = 'v1';
  late final ApiBaseHelper apiBaseHelper = ApiBaseHelper.light(
    Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: <String, dynamic>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    ),
  );

  FeedbackRepository({
    required String baseUrl,
    required String apiKey,
    required String userId,
    required String username,
  }) : _baseUrl = baseUrl,
       _apiKey = apiKey,
       _userId = userId,
       _username = username,
       _clientEmail = '$userId@shareektech.com';

  /// Build full API endpoint URL
  String _buildUrl(String endpoint) => '/api/$_apiVersion/$endpoint';

  /// Ensure user is authenticated with Astuto
  /// Returns the Astuto user ID, creating or fetching as needed
  Future<int?> _ensureUserAuthenticated() async {
    if (_astutoUserId != null) {
      return _astutoUserId;
    }

    try {
      // Try to get user by email first
      final Either<ApiException, AstutoUser> getUserResult =
          await getUserByEmail(_clientEmail);

      return getUserResult.fold(
        (ApiException error) async {
          // If user not found (404), create new user
          if (error is NotFoundException || error.message.contains('404')) {
            logger.i(
              'User not found with email $_clientEmail, creating new user...',
            );
            final Either<ApiException, int> createResult =
                await createOrGetUser(email: _clientEmail, fullName: _username);

            return createResult.fold(
              (ApiException createError) {
                logger.e('Failed to create user: $createError');
                return null;
              },
              (int userId) {
                _astutoUserId = userId;
                logger.i('Created new Astuto user with ID: $_astutoUserId');
                return _astutoUserId;
              },
            );
          }

          logger.e('Failed to get user by email: $error');
          return null;
        },
        (AstutoUser user) {
          _astutoUserId = user.id;
          logger.i('Found existing Astuto user with ID: $_astutoUserId');
          return _astutoUserId;
        },
      );
    } catch (error) {
      logger.e('Error ensuring user authentication: $error');
      return null;
    }
  }

  /// Wrapper for API calls that handles 401 Unauthorized by ensuring user auth
  Future<T> _withAuth<T>(Future<T> Function() apiCall) async {
    try {
      return await apiCall();
    } on UnauthorizedException catch (_) {
      // On 401, ensure user is authenticated and retry
      logger.w('Received 401 Unauthorized, authenticating user...');
      await _ensureUserAuthenticated();

      // Retry the API call after authentication
      return await apiCall();
    }
  }

  // ==================== BOARDS ====================

  /// List all boards
  /// GET /api/v1/boards
  Future<Either<ApiException, QueryList<AstutoBoard>>> getBoards() async {
    try {
      final String url = _buildUrl('boards');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final dynamic responseData = response.data;

      if (responseData == null) {
        return const Right<ApiException, QueryList<AstutoBoard>>(
          QueryList<AstutoBoard>(data: <AstutoBoard>[]),
        );
      }

      // Support both paginated envelope (Map) and top-level array (List)
      if (responseData is Map<String, dynamic>) {
        final QueryList<AstutoBoard> boards =
            QueryList<AstutoBoard>.fromResponse(
              responseData,
              (Map<String, dynamic> json) => AstutoBoard.fromJson(json),
            );

        return Right<ApiException, QueryList<AstutoBoard>>(boards);
      }

      if (responseData is List) {
        final List<AstutoBoard> items = responseData
            .where((e) => e != null)
            .map((dynamic e) => AstutoBoard.fromJson(e as Map<String, dynamic>))
            .toList();

        final QueryList<AstutoBoard> boards = QueryList<AstutoBoard>(
          data: items,
          currentPage: 1,
          lastPage: 1,
        );

        return Right<ApiException, QueryList<AstutoBoard>>(boards);
      }

      // Fallback: coerce to paginated shape
      final QueryList<AstutoBoard> boards = QueryList<AstutoBoard>.fromResponse(
        response.data as Map<String, dynamic>,
        (Map<String, dynamic> json) => AstutoBoard.fromJson(json),
      );

      return Right<ApiException, QueryList<AstutoBoard>>(boards);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<AstutoBoard>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoBoard>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get a specific board by ID or slug
  /// GET /api/v1/boards/{id}
  Future<Either<ApiException, AstutoBoard>> getBoard(String id) async {
    final String url = _buildUrl('boards/$id');
    try {
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final AstutoBoard board = AstutoBoard.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoBoard>(board);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoBoard>(error);
    } catch (error) {
      return Left<ApiException, AstutoBoard>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a new board (requires admin role)
  /// POST /api/v1/boards
  Future<Either<ApiException, int>> createBoard({
    required String name,
    String? slug,
    String? description,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'name': name,
        if (slug != null) 'slug': slug,
        if (description != null) 'description': description,
      };

      final String url = _buildUrl('boards');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final int boardId = response.data['id'] as int;
      return Right<ApiException, int>(boardId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== POSTS ====================

  /// List posts with optional filters
  /// GET /api/v1/posts
  Future<Either<ApiException, QueryList<AstutoPost>>> getPosts({
    required int boardId,
    int? limit,
    int? offset,
    int? userId,
  }) async => _withAuth(() async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
        'board_id': boardId,
        if (userId != null) 'user_id': userId,
      };

      logger.i('Body: $body');

      final String url = _buildUrl('posts');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        body: body,
      );

      logger.d(
        'FeedbackRepository.getPosts: Fetched posts successfully\nResponse: ${response.data}',
      );

      final dynamic responseData = response.data;

      if (responseData == null) {
        return const Right<ApiException, QueryList<AstutoPost>>(
          QueryList<AstutoPost>(data: <AstutoPost>[]),
        );
      }

      // Support two shapes:
      // 1) Paginated response (Map) -> QueryList.fromResponse
      // 2) Top-level array of posts -> convert into a QueryList with a single page
      if (responseData is Map<String, dynamic>) {
        final QueryList<AstutoPost> posts = QueryList<AstutoPost>.fromResponse(
          responseData,
          (Map<String, dynamic> json) => AstutoPost.fromJson(json),
        );

        return Right<ApiException, QueryList<AstutoPost>>(posts);
      }

      if (responseData is List) {
        final List<AstutoPost> items = responseData
            .where((e) => e != null)
            .map((dynamic e) => AstutoPost.fromJson(e as Map<String, dynamic>))
            .toList();

        // If API returned a plain list, assume single page (current=1, last=1).
        final QueryList<AstutoPost> posts = QueryList<AstutoPost>(
          data: items,
          currentPage: 1,
          lastPage: 1,
        );

        return Right<ApiException, QueryList<AstutoPost>>(posts);
      }

      // Fallback: try to coerce into fromResponse to preserve behaviour
      final QueryList<AstutoPost> posts = QueryList<AstutoPost>.fromResponse(
        response.data as Map<String, dynamic>,
        (Map<String, dynamic> json) => AstutoPost.fromJson(json),
      );

      return Right<ApiException, QueryList<AstutoPost>>(posts);
    } on ApiException catch (error) {
      logger.e('FeedbackRepository.getPosts: Failed to fetch posts: $error');
      return Left<ApiException, QueryList<AstutoPost>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoPost>>(
        UnknownException(message: error.toString()),
      );
    }
  });

  /// Get a specific post by ID
  /// GET /api/v1/posts/{id}
  Future<Either<ApiException, AstutoPost>> getPost(int id) async {
    final String url = _buildUrl('posts/$id');
    try {
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final AstutoPost post = AstutoPost.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoPost>(post);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoPost>(error);
    } catch (error) {
      return Left<ApiException, AstutoPost>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a new post/idea
  /// POST /api/v1/posts
  Future<Either<ApiException, int>> createPost({
    required String title,
    String? description,
    required int boardId,
    int? impersonatedUserId,
  }) async => _withAuth(() async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'title': title,
        'board_id': boardId,
        if (description != null) 'description': description,
        if (impersonatedUserId != null)
          'impersonated_user_id': impersonatedUserId,
      };

      final String url = _buildUrl('posts');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final int postId = response.data['id'] as int;
      return Right<ApiException, int>(postId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  });

  /// Update a post
  /// PUT /api/v1/posts/{id}
  Future<Either<ApiException, int>> updatePost({
    required int id,
    String? title,
    String? description,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        if (title != null) 'title': title,
        if (description != null) 'description': description,
      };

      final String url = _buildUrl('posts/$id');
      final Response<dynamic> response = await apiBaseHelper.put(
        endpoint: url,
        body: body,
      );

      final int postId = response.data['id'] as int;
      return Right<ApiException, int>(postId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a post
  /// DELETE /api/v1/posts/{id}
  Future<Either<ApiException, int>> deletePost(int id) async {
    final String url = _buildUrl('posts/$id');
    try {
      final Response<dynamic> response = await apiBaseHelper.delete(
        endpoint: url,
      );

      final int postId = response.data['id'] as int;
      return Right<ApiException, int>(postId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Update post board (move to another board)
  /// PUT /api/v1/posts/{id}/update_board
  Future<Either<ApiException, int>> updatePostBoard({
    required int postId,
    required int boardId,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{'board_id': boardId};

      final String url = _buildUrl('posts/$postId/update_board');
      final Response<dynamic> response = await apiBaseHelper.put(
        endpoint: url,
        body: body,
      );

      final int id = response.data['id'] as int;
      return Right<ApiException, int>(id);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Update post status
  /// PUT /api/v1/posts/{id}/update_status
  Future<Either<ApiException, int>> updatePostStatus({
    required int postId,
    required int? postStatusId,
    int? impersonatedUserId,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'post_status_id': postStatusId,
        if (impersonatedUserId != null)
          'impersonated_user_id': impersonatedUserId,
      };

      final String url = _buildUrl('posts/$postId/update_status');
      final Response<dynamic> response = await apiBaseHelper.put(
        endpoint: url,
        body: body,
      );

      final int id = response.data['id'] as int;
      return Right<ApiException, int>(id);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Approve a post pending approval
  /// PUT /api/v1/posts/{id}/approve
  Future<Either<ApiException, int>> approvePost(int id) async {
    final String url = _buildUrl('posts/$id/approve');
    try {
      final Response<dynamic> response = await apiBaseHelper.put(endpoint: url);

      final int postId = response.data['id'] as int;
      return Right<ApiException, int>(postId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Reject a post pending approval
  /// PUT /api/v1/posts/{id}/reject
  Future<Either<ApiException, int>> rejectPost(int id) async {
    final String url = _buildUrl('posts/$id/reject');
    try {
      final Response<dynamic> response = await apiBaseHelper.put(endpoint: url);

      final int postId = response.data['id'] as int;
      return Right<ApiException, int>(postId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== COMMENTS ====================

  /// List comments with optional filters
  /// GET /api/v1/comments
  Future<Either<ApiException, QueryList<AstutoComment>>> getComments({
    int? postId,
    int? limit,
    int? offset,
  }) async {
    try {
      final Map<String, dynamic> queryParams = <String, dynamic>{
        if (postId != null) 'post_id': postId,
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
      };

      final String url = _buildUrl('comments');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        queryParameters: queryParams,
      );

      final QueryList<AstutoComment> comments =
          QueryList<AstutoComment>.fromResponse(
            response.data as Map<String, dynamic>,
            (Map<String, dynamic> json) => AstutoComment.fromJson(json),
          );

      return Right<ApiException, QueryList<AstutoComment>>(comments);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<AstutoComment>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoComment>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get a specific comment by ID
  /// GET /api/v1/comments/{id}
  Future<Either<ApiException, AstutoComment>> getComment(int id) async {
    try {
      final String url = _buildUrl('comments/$id');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final AstutoComment comment = AstutoComment.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoComment>(comment);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoComment>(error);
    } catch (error) {
      return Left<ApiException, AstutoComment>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a new comment
  /// POST /api/v1/comments
  Future<Either<ApiException, int>> createComment({
    required String body,
    required int postId,
    int? parentId,
    bool? isPostUpdate,
    int? impersonatedUserId,
  }) async => _withAuth(() async {
    try {
      final Map<String, dynamic> requestBody = <String, dynamic>{
        'body': body,
        'post_id': postId,
        if (parentId != null) 'parent_id': parentId,
        if (isPostUpdate != null) 'is_post_update': isPostUpdate,
        if (impersonatedUserId != null)
          'impersonated_user_id': impersonatedUserId,
      };

      final String url = _buildUrl('comments');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: requestBody,
      );

      final int commentId = response.data['id'] as int;
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  });

  /// Update a comment
  /// PUT /api/v1/comments/{id}
  Future<Either<ApiException, int>> updateComment({
    required int id,
    required String body,
  }) async {
    try {
      final Map<String, dynamic> requestBody = <String, dynamic>{'body': body};

      final String url = _buildUrl('comments/$id');
      final Response<dynamic> response = await apiBaseHelper.put(
        endpoint: url,
        body: requestBody,
      );

      final int commentId = response.data['id'] as int;
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a comment
  /// DELETE /api/v1/comments/{id}
  Future<Either<ApiException, int>> deleteComment(int id) async {
    try {
      final String url = _buildUrl('comments/$id');
      final Response<dynamic> response = await apiBaseHelper.delete(
        endpoint: url,
        body: null,
      );

      final int commentId = response.data['id'] as int;
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Mark comment as post update
  /// PUT /api/v1/comments/{id}/mark_as_post_update
  Future<Either<ApiException, int>> markCommentAsPostUpdate(int id) async {
    try {
      final String url = _buildUrl('comments/$id/mark_as_post_update');
      final Response<dynamic> response = await apiBaseHelper.put(endpoint: url);

      final int commentId = response.data['id'] as int;
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Unmark comment as post update
  /// PUT /api/v1/comments/{id}/unmark_as_post_update
  Future<Either<ApiException, int>> unmarkCommentAsPostUpdate(int id) async {
    try {
      final String url = _buildUrl('comments/$id/unmark_as_post_update');
      final Response<dynamic> response = await apiBaseHelper.put(endpoint: url);

      final int commentId = response.data['id'] as int;
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== VOTES ====================

  /// List votes with optional filters
  /// GET /api/v1/votes
  Future<Either<ApiException, QueryList<AstutoVote>>> getVotes({
    int? postId,
    int? limit,
    int? offset,
  }) async {
    try {
      final Map<String, dynamic> queryParams = <String, dynamic>{
        if (postId != null) 'post_id': postId,
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
      };

      final String url = _buildUrl('votes');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        queryParameters: queryParams,
      );

      final QueryList<AstutoVote> votes = QueryList<AstutoVote>(
        data: (response.data as List<dynamic>)
            .map((dynamic e) => AstutoVote.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

      return Right<ApiException, QueryList<AstutoVote>>(votes);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<AstutoVote>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoVote>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get a specific vote by ID
  /// GET /api/v1/votes/{id}
  Future<Either<ApiException, AstutoVote>> getVote(int id) async {
    try {
      final String url = _buildUrl('votes/$id');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final AstutoVote vote = AstutoVote.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoVote>(vote);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoVote>(error);
    } catch (error) {
      return Left<ApiException, AstutoVote>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a vote for a post
  /// POST /api/v1/votes
  Future<Either<ApiException, int>> createVote({required int postId}) async =>
      _withAuth(() async {
        try {
          final Map<String, dynamic> body = <String, dynamic>{
            'post_id': postId,
            'impersonated_user_id': _astutoUserId,
          };

          final String url = _buildUrl('votes');
          final Response<dynamic> response = await apiBaseHelper.post(
            endpoint: url,
            body: body,
          );

          final int voteId = response.data['id'] as int;
          return Right<ApiException, int>(voteId);
        } on ApiException catch (error) {
          return Left<ApiException, int>(error);
        } catch (error) {
          return Left<ApiException, int>(
            UnknownException(message: error.toString()),
          );
        }
      });

  /// Delete a vote
  /// DELETE /api/v1/votes/{id}
  Future<Either<ApiException, int>> deleteVote(int id) async =>
      _withAuth(() async {
        try {
          final String url = _buildUrl('votes/$id');
          final Response<dynamic> response = await apiBaseHelper.delete(
            endpoint: url,
            body: <String, int?>{'impersonated_user_id': _astutoUserId},
          );

          final int voteId = response.data['id'] as int;
          return Right<ApiException, int>(voteId);
        } on ApiException catch (error) {
          return Left<ApiException, int>(error);
        } catch (error) {
          return Left<ApiException, int>(
            UnknownException(message: error.toString()),
          );
        }
      });

  // ==================== POST STATUSES ====================

  /// List all post statuses
  /// GET /api/v1/post_statuses
  Future<Either<ApiException, QueryList<AstutoPostStatus>>>
  getPostStatuses() async {
    try {
      final String url = _buildUrl('post_statuses');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);
      final QueryList<AstutoPostStatus> statuses =
          QueryList<AstutoPostStatus>.fromResponse(
            response.data as Map<String, dynamic>,
            (Map<String, dynamic> json) => AstutoPostStatus.fromJson(json),
          );

      return Right<ApiException, QueryList<AstutoPostStatus>>(statuses);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<AstutoPostStatus>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoPostStatus>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== USERS ====================

  /// List users with optional filters
  /// GET /api/v1/users
  Future<Either<ApiException, QueryList<AstutoUser>>> getUsers({
    int? limit,
    int? offset,
  }) async {
    try {
      final Map<String, dynamic> queryParams = <String, dynamic>{
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
      };

      final String url = _buildUrl('users');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        queryParameters: queryParams,
      );

      final QueryList<AstutoUser> users = QueryList<AstutoUser>.fromResponse(
        response.data as Map<String, dynamic>,
        (Map<String, dynamic> json) => AstutoUser.fromJson(json),
      );

      return Right<ApiException, QueryList<AstutoUser>>(users);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<AstutoUser>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<AstutoUser>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get a specific user by ID
  /// GET /api/v1/users/{id}
  Future<Either<ApiException, AstutoUser>> getUser(String id) async {
    try {
      final String url = _buildUrl('users/$id');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final AstutoUser user = AstutoUser.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoUser>(user);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoUser>(error);
    } catch (error) {
      return Left<ApiException, AstutoUser>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get user by email
  /// GET /api/v1/users/get_by_email
  Future<Either<ApiException, AstutoUser>> getUserByEmail(String email) async {
    try {
      final Map<String, dynamic> queryParams = <String, dynamic>{
        'email': email,
      };

      final String url = _buildUrl('users/get_by_email');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        queryParameters: queryParams,
      );

      final AstutoUser user = AstutoUser.fromJson(
        response.data as Map<String, dynamic>,
      );

      return Right<ApiException, AstutoUser>(user);
    } on ApiException catch (error) {
      return Left<ApiException, AstutoUser>(error);
    } catch (error) {
      return Left<ApiException, AstutoUser>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create or get user (useful for impersonation)
  /// POST /api/v1/users
  Future<Either<ApiException, int>> createOrGetUser({
    required String email,
    String? fullName,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'email': email,
        if (fullName != null) 'full_name': fullName,
      };

      final String url = _buildUrl('users');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final int userId = response.data['id'] as int;
      return Right<ApiException, int>(userId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Block a user
  /// PUT /api/v1/users/{id}/block
  Future<Either<ApiException, int>> blockUser(String id) async {
    try {
      final String url = _buildUrl('users/$id/block');
      final Response<dynamic> response = await apiBaseHelper.put(endpoint: url);

      final int userId = response.data['id'] as int;
      return Right<ApiException, int>(userId);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }
}
