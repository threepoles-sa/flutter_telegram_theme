import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/fider/fider_comment.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';
import 'package:salon_template/data/models/fider/fider_vote.dart';
import 'package:three_poles_core_app/global.dart';

bool kDebugSimulateNetworkDelay =
    Env.feedbackApiUrl.contains('10.0.2.2') ||
    Env.feedbackApiUrl.contains('localhost');
const Duration kDebugNetworkDelay = Duration(milliseconds: 500);

Future<void> _debugDelay() async {
  if (kDebugSimulateNetworkDelay) {
    await Future<void>.delayed(kDebugNetworkDelay);
  }
}

class FiderAutoCreateUserInterceptor extends Interceptor {
  final String _baseUrl;
  final String _apiKey;
  final String? _impersonateUserName;
  final String? _impersonateUserReference;
  final Dio? _parentDio; // the Dio instance used by the repository

  bool _isCreatingUser = false;

  FiderAutoCreateUserInterceptor({
    required String baseUrl,
    required String apiKey,
    String? impersonateUserName,
    String? impersonateUserReference,
    Dio? parentDio,
  }) : _baseUrl = baseUrl,
       _apiKey = apiKey,
       _impersonateUserName = impersonateUserName,
       _impersonateUserReference = impersonateUserReference,
       _parentDio = parentDio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 400 &&
        _impersonateUserReference != null &&
        !_isCreatingUser) {
      final dynamic data = err.response?.data;

      if (data is Map<String, dynamic> && data['errors'] != null) {
        final List<dynamic> errors = data['errors'] as List<dynamic>;

        final bool isUserNotFoundError = errors.any((error) {
          if (error is Map<String, dynamic>) {
            final String? message = error['message'] as String?;
            return message != null &&
                message.toLowerCase().contains('user not found') &&
                message.toLowerCase().contains('impersonate');
          }
          return false;
        });

        if (isUserNotFoundError) {
          logger.w(
            'User #$_impersonateUserReference not found for impersonation. Attempting to create user...',
          );

          final int? createdUserId = await _createMissingUser();

          if (createdUserId != null) {
            logger.i(
              'User created successfully (ID: $createdUserId). Retrying original request...',
            );

            try {
              if (_parentDio != null) {
                _parentDio.options.headers['X-Fider-UserID'] = createdUserId
                    .toString();
                logger.d('Updated parent Dio X-Fider-UserID to $createdUserId');
              }

              final RequestOptions requestOptions = err.requestOptions;

              final Map<String, dynamic> retryHeaders = <String, dynamic>{
                ...requestOptions.headers,
                'X-Fider-UserID': createdUserId.toString(),
              };

              try {
                Response<dynamic> response;

                if (_parentDio != null) {
                  _parentDio.options.headers['X-Fider-UserID'] = createdUserId
                      .toString();
                  logger.d(
                    'Updated parent Dio X-Fider-UserID to $createdUserId',
                  );

                  response = await _parentDio.request<dynamic>(
                    requestOptions.path,
                    data: requestOptions.data,
                    queryParameters: requestOptions.queryParameters,
                    options: Options(
                      method: requestOptions.method,
                      headers: retryHeaders,
                    ),
                  );
                } else {
                  response =
                      await Dio(
                        BaseOptions(
                          baseUrl: _baseUrl,
                          headers: <String, dynamic>{
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $_apiKey',
                            'X-Fider-UserID': createdUserId.toString(),
                          },
                        ),
                      ).request<dynamic>(
                        requestOptions.path,
                        data: requestOptions.data,
                        queryParameters: requestOptions.queryParameters,
                        options: Options(
                          method: requestOptions.method,
                          headers: requestOptions.headers,
                        ),
                      );
                }

                return handler.resolve(response);
              } catch (e) {
                logger.e('Failed to retry request after user creation: $e');
                return handler.next(err);
              }
            } catch (e) {
              logger.e('Failed to retry request after user creation: $e');
              return handler.next(err);
            }
          } else {
            logger.e('Failed to create missing user');
          }
        }
      }
    }

    return handler.next(err);
  }

  Future<int?> _createMissingUser() async {
    if (_isCreatingUser) {
      return null;
    }

    _isCreatingUser = true;

    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'name': _impersonateUserName ?? 'User #$_impersonateUserReference',
        if (_impersonateUserReference != null)
          'reference': _impersonateUserReference,
      };

      final Dio dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          headers: <String, dynamic>{
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_apiKey',
          },
        ),
      );

      final Response<dynamic> response = await dio.post<dynamic>(
        '/api/v1/users',
        data: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final int? createdUserId = response.data['id'] as int?;
        logger.i(
          'Successfully created user: ${body['name']} '
          '(ID: $createdUserId, Reference: ${body['reference']})',
        );
        return createdUserId;
      }

      return null;
    } catch (e) {
      logger.e('Error creating user: $e');
      return null;
    } finally {
      _isCreatingUser = false;
    }
  }
}

/// Fider API Repository - https://docs.fider.io/api/
/// Auto-creates missing users when impersonation fails
class FeedbackRepository {
  final String _baseUrl;
  final String _apiKey;
  // ignore: unused_field
  final String? _impersonateUserName;
  // ignore: unused_field
  final String? _impersonateUserReference;

  static const String _apiVersion = 'v1';
  late final ApiBaseHelper apiBaseHelper;
  late final Dio _dio;

  FeedbackRepository({
    required String baseUrl,
    required String apiKey,
    String? impersonateUserName,
    String? impersonateUserReference,
  }) : _baseUrl = baseUrl,
       _apiKey = apiKey,
       _impersonateUserName = impersonateUserName,
       _impersonateUserReference = impersonateUserReference {
    // Create Dio instance with auto-create user interceptor
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: <String, dynamic>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
          if (impersonateUserReference != null)
            'X-Fider-UserID': impersonateUserReference,
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );

    // Add the auto-create user interceptor
    _dio.interceptors.add(
      FiderAutoCreateUserInterceptor(
        baseUrl: baseUrl,
        apiKey: apiKey,
        impersonateUserName: impersonateUserName,
        impersonateUserReference: impersonateUserReference,
        parentDio: _dio,
      ),
    );

    apiBaseHelper = ApiBaseHelper.light(_dio);
  }

  String _buildUrl(String endpoint) => '/api/$_apiVersion/$endpoint';

  Future<Response<dynamic>> _makeAdminRequest({
    required String method,
    required String url,
    Map<String, dynamic>? data,
  }) async {
    // Create a clean Dio instance without X-Fider-UserID header
    final Dio adminDio = Dio(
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
    );

    try {
      return await adminDio.request<dynamic>(
        url,
        data: data,
        options: Options(method: method),
      );
    } on DioException catch (e) {
      if (e.response != null) {
        final int statusCode = e.response!.statusCode ?? 0;
        final dynamic responseData = e.response!.data;

        String message = 'حدث خطأ';
        if (responseData is Map && responseData.containsKey('message')) {
          message = responseData['message'].toString();
        } else if (responseData is String) {
          message = responseData;
        }

        throw UnknownException(message: 'HTTP $statusCode: $message');
      }
      throw UnknownException(message: e.message ?? 'حدث خطأ');
    }
  }

  Future<Either<ApiException, List<FiderPost>>> getPosts({
    String? query,
    String? view,
    int? limit,
    String? tags,
  }) async {
    try {
      await _debugDelay();

      final Map<String, dynamic> queryParams = <String, dynamic>{
        if (query != null) 'query': query,
        if (view != null) 'view': view,
        if (limit != null) 'limit': limit,
        if (tags != null) 'tags': tags,
      };

      final String url = _buildUrl('posts');
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: url,
        queryParameters: queryParams,
      );

      final List<dynamic> responseData = response.data as List<dynamic>;
      final List<FiderPost> posts = responseData
          .map((e) => FiderPost.fromJson(e as Map<String, dynamic>))
          .toList();

      logger.i('Fetched ${posts.length} posts');
      return Right<ApiException, List<FiderPost>>(posts);
    } on ApiException catch (error) {
      logger.e('Failed to fetch posts: $error');
      return Left<ApiException, List<FiderPost>>(error);
    } catch (error) {
      logger.e('Unexpected error fetching posts: $error');
      return Left<ApiException, List<FiderPost>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  Future<Either<ApiException, FiderPost>> getPost(int number) async {
    try {
      await _debugDelay();

      final String url = _buildUrl('posts/$number');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final FiderPost post = FiderPost.fromJson(
        response.data as Map<String, dynamic>,
      );

      logger.i('Fetched post #$number: ${post.title}');
      return Right<ApiException, FiderPost>(post);
    } on ApiException catch (error) {
      logger.e('Failed to fetch post #$number: $error');
      return Left<ApiException, FiderPost>(error);
    } catch (error) {
      logger.e('Unexpected error fetching post #$number: $error');
      return Left<ApiException, FiderPost>(
        UnknownException(message: error.toString()),
      );
    }
  }

  Future<Either<ApiException, int>> createPost({
    required String title,
    String? description,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final Map<String, dynamic> body = <String, dynamic>{
        'title': title,
        if (description != null) 'description': description,
      };

      final String url = _buildUrl('posts');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      // CREATE POST only returns: { "id": 6848, "number": 47, "title": "...", "slug": "..." }
      // We only need the number to proceed with tagging and fetching full data
      final int postNumber = response.data['number'] as int;

      logger.i('Created post #$postNumber: $title');
      return Right<ApiException, int>(postNumber);
    } on ApiException catch (error) {
      logger.e('Failed to create post: $error');
      return Left<ApiException, int>(error);
    } catch (error) {
      logger.e('Unexpected error creating post: $error');
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Update a post (requires Collaborator or Administrator role)
  /// PUT /api/v1/posts/{number}
  /// Fider API: https://docs.fider.io/api/posts/#edit-post
  Future<Either<ApiException, bool>> updatePost({
    required int number,
    required String title,
    String? description,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'title': title,
        if (description != null) 'description': description,
      };

      final String url = _buildUrl('posts/$number');
      await apiBaseHelper.put(endpoint: url, body: body);

      logger.i('Updated post #$number');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to update post #$number: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error updating post #$number: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a post (requires Administrator role)
  /// DELETE /api/v1/posts/{number}
  /// Fider API: https://docs.fider.io/api/posts/#delete-post
  Future<Either<ApiException, bool>> deletePost({
    required int number,
    String? reason,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        if (reason != null) 'text': reason,
      };

      final String url = _buildUrl('posts/$number');
      await apiBaseHelper.delete(endpoint: url, body: body);

      logger.i('Deleted post #$number');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to delete post #$number: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error deleting post #$number: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Respond to a post (change status) (requires Collaborator or Administrator role)
  /// PUT /api/v1/posts/{number}/status
  /// Fider API: https://docs.fider.io/api/posts/#respond-post
  ///
  /// Parameters:
  /// - [status]: 'open', 'planned', 'started', 'completed', 'declined', 'duplicate'
  /// - [text]: Optional description of the status
  /// - [originalNumber]: Required when status is 'duplicate' - the post to merge into
  Future<Either<ApiException, bool>> respondToPost({
    required int number,
    required String status,
    String? text,
    int? originalNumber,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'status': status,
        if (text != null) 'text': text,
        if (originalNumber != null) 'originalNumber': originalNumber,
      };

      final String url = _buildUrl('posts/$number/status');
      await apiBaseHelper.put(endpoint: url, body: body);

      logger.i('Updated post #$number status to $status');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to respond to post #$number: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error responding to post #$number: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== VOTES ====================

  /// Create a vote for a post
  /// POST /api/v1/posts/{number}/votes
  /// Fider API: https://docs.fider.io/api/votes/#add-vote
  /// Requires authentication
  Future<Either<ApiException, bool>> createVote({
    required int postNumber,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('posts/$postNumber/votes');
      await apiBaseHelper.post(endpoint: url, body: <String, dynamic>{});

      logger.i('Successfully voted on post #$postNumber');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to vote on post #$postNumber: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error voting on post #$postNumber: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a vote from a post (removes current user's vote)
  /// DELETE /api/v1/posts/{number}/votes
  /// Fider API: https://docs.fider.io/api/votes/#remove-vote
  /// Requires authentication
  Future<Either<ApiException, bool>> deleteVote(int postNumber) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('posts/$postNumber/votes');
      await apiBaseHelper.delete(endpoint: url);

      logger.i('Successfully removed vote from post #$postNumber');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to remove vote from post #$postNumber: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error removing vote from post #$postNumber: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// List votes for a specific post (requires Collaborator or Administrator role)
  /// GET /api/v1/posts/{number}/votes
  /// Fider API: https://docs.fider.io/api/votes/#list-post-votes
  Future<Either<ApiException, List<FiderVote>>> getVotesForPost({
    required int postNumber,
  }) async {
    try {
      final String url = _buildUrl('posts/$postNumber/votes');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final List<dynamic> responseData = response.data as List<dynamic>;
      final List<FiderVote> votes = responseData
          .map((e) => FiderVote.fromJson(e as Map<String, dynamic>))
          .toList();

      logger.i('Fetched ${votes.length} votes for post #$postNumber');
      return Right<ApiException, List<FiderVote>>(votes);
    } on ApiException catch (error) {
      logger.e('Failed to fetch votes for post #$postNumber: $error');
      return Left<ApiException, List<FiderVote>>(error);
    } catch (error) {
      logger.e('Unexpected error fetching votes for post #$postNumber: $error');
      return Left<ApiException, List<FiderVote>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== COMMENTS ====================

  /// List comments for a post
  /// GET /api/v1/posts/{number}/comments
  /// Fider API: https://docs.fider.io/api/comments/#list-comments
  Future<Either<ApiException, List<FiderComment>>> getComments({
    required int postNumber,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('posts/$postNumber/comments');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final List<dynamic> responseData = response.data as List<dynamic>;
      final List<FiderComment> comments = responseData
          .map((e) => FiderComment.fromJson(e as Map<String, dynamic>))
          .toList();

      logger.i('Fetched ${comments.length} comments for post #$postNumber');
      return Right<ApiException, List<FiderComment>>(comments);
    } on ApiException catch (error) {
      logger.e('Failed to fetch comments for post #$postNumber: $error');
      return Left<ApiException, List<FiderComment>>(error);
    } catch (error) {
      logger.e(
        'Unexpected error fetching comments for post #$postNumber: $error',
      );
      return Left<ApiException, List<FiderComment>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Get a specific comment
  /// GET /api/v1/posts/{number}/comments/{id}
  /// Fider API: https://docs.fider.io/api/comments/#get-comment
  Future<Either<ApiException, FiderComment>> getComment({
    required int postNumber,
    required int commentId,
  }) async {
    try {
      final String url = _buildUrl('posts/$postNumber/comments/$commentId');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final FiderComment comment = FiderComment.fromJson(
        response.data as Map<String, dynamic>,
      );

      logger.i('Fetched comment #$commentId for post #$postNumber');
      return Right<ApiException, FiderComment>(comment);
    } on ApiException catch (error) {
      logger.e('Failed to fetch comment #$commentId: $error');
      return Left<ApiException, FiderComment>(error);
    } catch (error) {
      logger.e('Unexpected error fetching comment #$commentId: $error');
      return Left<ApiException, FiderComment>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a comment on a post
  /// POST /api/v1/posts/{number}/comments
  /// Fider API: https://docs.fider.io/api/comments/#add-comment
  /// Requires authentication
  Future<Either<ApiException, int>> createComment({
    required int postNumber,
    required String content,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final Map<String, dynamic> body = <String, dynamic>{'content': content};

      final String url = _buildUrl('posts/$postNumber/comments');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final int commentId = response.data['id'] as int;
      logger.i('Created comment #$commentId on post #$postNumber');
      return Right<ApiException, int>(commentId);
    } on ApiException catch (error) {
      logger.e('Failed to create comment on post #$postNumber: $error');
      return Left<ApiException, int>(error);
    } catch (error) {
      logger.e(
        'Unexpected error creating comment on post #$postNumber: $error',
      );
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Update a comment (requires Collaborator or Administrator role)
  /// PUT /api/v1/posts/{number}/comments/{id}
  /// Fider API: https://docs.fider.io/api/comments/#edit-comment
  Future<Either<ApiException, bool>> updateComment({
    required int postNumber,
    required int commentId,
    required String content,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{'content': content};

      final String url = _buildUrl('posts/$postNumber/comments/$commentId');
      await apiBaseHelper.put(endpoint: url, body: body);

      logger.i('Updated comment #$commentId');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to update comment #$commentId: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error updating comment #$commentId: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a comment (requires Collaborator or Administrator role)
  /// DELETE /api/v1/posts/{number}/comments/{id}
  /// Fider API: https://docs.fider.io/api/comments/#delete-comment
  Future<Either<ApiException, bool>> deleteComment({
    required int postNumber,
    required int commentId,
  }) async {
    try {
      final String url = _buildUrl('posts/$postNumber/comments/$commentId');
      await apiBaseHelper.delete(endpoint: url);

      logger.i('Deleted comment #$commentId');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to delete comment #$commentId: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error deleting comment #$commentId: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== TAGS ====================

  /// List all tags
  /// GET /api/v1/tags
  /// Fider API: https://docs.fider.io/api/tags/#list-tags
  /// Private tags only returned for admin/collaborator roles
  Future<Either<ApiException, List<FiderTag>>> getTags() async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('tags');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final List<dynamic> responseData = response.data as List<dynamic>;
      final List<FiderTag> tags = responseData
          .map((e) => FiderTag.fromJson(e as Map<String, dynamic>))
          .toList();

      logger.i('Fetched ${tags.length} tags');
      return Right<ApiException, List<FiderTag>>(tags);
    } on ApiException catch (error) {
      logger.e('Failed to fetch tags: $error');
      return Left<ApiException, List<FiderTag>>(error);
    } catch (error) {
      logger.e('Unexpected error fetching tags: $error');
      return Left<ApiException, List<FiderTag>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a new tag (requires Administrator role)
  /// POST /api/v1/tags
  /// Fider API: https://docs.fider.io/api/tags/#create-tag
  Future<Either<ApiException, FiderTag>> createTag({
    required String name,
    required String color,
    required bool isPublic,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'name': name,
        'color': color,
        'isPublic': isPublic,
      };

      final String url = _buildUrl('tags');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final FiderTag tag = FiderTag.fromJson(
        response.data as Map<String, dynamic>,
      );

      logger.i('Created tag: ${tag.name} (${tag.slug})');
      return Right<ApiException, FiderTag>(tag);
    } on ApiException catch (error) {
      logger.e('Failed to create tag: $error');
      return Left<ApiException, FiderTag>(error);
    } catch (error) {
      logger.e('Unexpected error creating tag: $error');
      return Left<ApiException, FiderTag>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Update a tag (requires Administrator role)
  /// PUT /api/v1/tags/{slug}
  /// Fider API: https://docs.fider.io/api/tags/#edit-tag
  Future<Either<ApiException, FiderTag>> updateTag({
    required String slug,
    required String name,
    required String color,
    required bool isPublic,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'name': name,
        'color': color,
        'isPublic': isPublic,
      };

      final String url = _buildUrl('tags/$slug');
      final Response<dynamic> response = await apiBaseHelper.put(
        endpoint: url,
        body: body,
      );

      final FiderTag tag = FiderTag.fromJson(
        response.data as Map<String, dynamic>,
      );

      logger.i('Updated tag: ${tag.slug}');
      return Right<ApiException, FiderTag>(tag);
    } on ApiException catch (error) {
      logger.e('Failed to update tag $slug: $error');
      return Left<ApiException, FiderTag>(error);
    } catch (error) {
      logger.e('Unexpected error updating tag $slug: $error');
      return Left<ApiException, FiderTag>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Delete a tag (requires Administrator role)
  /// DELETE /api/v1/tags/{slug}
  /// Fider API: https://docs.fider.io/api/tags/#delete-tag
  Future<Either<ApiException, bool>> deleteTag({required String slug}) async {
    try {
      final String url = _buildUrl('tags/$slug');
      await apiBaseHelper.delete(endpoint: url);

      logger.i('Deleted tag: $slug');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to delete tag $slug: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error deleting tag $slug: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Add a tag to a post (requires Collaborator or Administrator role)
  /// POST /api/v1/posts/{number}/tags/{slug}
  /// Fider API: https://docs.fider.io/api/tags/#tag-post
  ///
  /// Note: This method uses direct API key permissions (no impersonation)
  /// because tagging requires Collaborator/Administrator role.
  Future<Either<ApiException, bool>> tagPost({
    required int postNumber,
    required String tagSlug,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('posts/$postNumber/tags/$tagSlug');

      // Use admin privileges (no impersonation) for tag operations
      await _makeAdminRequest(
        method: 'POST',
        url: url,
        data: <String, dynamic>{},
      );

      logger.i('Tagged post #$postNumber with $tagSlug');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to tag post #$postNumber: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error tagging post #$postNumber: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Remove a tag from a post (requires Collaborator or Administrator role)
  /// DELETE /api/v1/posts/{number}/tags/{slug}
  /// Fider API: https://docs.fider.io/api/tags/#untag-post
  ///
  /// Note: This method uses direct API key permissions (no impersonation)
  /// because untagging requires Collaborator/Administrator role.
  Future<Either<ApiException, bool>> untagPost({
    required int postNumber,
    required String tagSlug,
  }) async {
    try {
      // Debug: Simulate network delay for testing loading states
      await _debugDelay();

      final String url = _buildUrl('posts/$postNumber/tags/$tagSlug');

      // Use admin privileges (no impersonation) for tag operations
      await _makeAdminRequest(method: 'DELETE', url: url);

      logger.i('Removed tag $tagSlug from post #$postNumber');
      return const Right<ApiException, bool>(true);
    } on ApiException catch (error) {
      logger.e('Failed to untag post #$postNumber: $error');
      return Left<ApiException, bool>(error);
    } catch (error) {
      logger.e('Unexpected error untagging post #$postNumber: $error');
      return Left<ApiException, bool>(
        UnknownException(message: error.toString()),
      );
    }
  }

  // ==================== USERS ====================

  /// List all users (requires Collaborator or Administrator role)
  /// GET /api/v1/users
  /// Fider API: https://docs.fider.io/api/users/#list-users
  Future<Either<ApiException, List<FiderUser>>> getUsers() async {
    try {
      final String url = _buildUrl('users');
      final Response<dynamic> response = await apiBaseHelper.get(endpoint: url);

      final List<dynamic> responseData = response.data as List<dynamic>;
      final List<FiderUser> users = responseData
          .map((e) => FiderUser.fromJson(e as Map<String, dynamic>))
          .toList();

      logger.i('Fetched ${users.length} users');
      return Right<ApiException, List<FiderUser>>(users);
    } on ApiException catch (error) {
      logger.e('Failed to fetch users: $error');
      return Left<ApiException, List<FiderUser>>(error);
    } catch (error) {
      logger.e('Unexpected error fetching users: $error');
      return Left<ApiException, List<FiderUser>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  /// Create a user (requires Administrator role)
  /// POST /api/v1/users
  /// Fider API: https://docs.fider.io/api/users/#create-user
  ///
  /// Note: If user already exists with given email or reference, returns existing user ID
  Future<Either<ApiException, int>> createUser({
    required String name,
    String? email,
    String? reference,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'name': name,
        if (email != null) 'email': email,
        if (reference != null) 'reference': reference,
      };

      final String url = _buildUrl('users');
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: url,
        body: body,
      );

      final int userId = response.data['id'] as int;
      logger.i('Created/found user: $name (ID: $userId)');
      return Right<ApiException, int>(userId);
    } on ApiException catch (error) {
      logger.e('Failed to create user: $error');
      return Left<ApiException, int>(error);
    } catch (error) {
      logger.e('Unexpected error creating user: $error');
      return Left<ApiException, int>(
        UnknownException(message: error.toString()),
      );
    }
  }
}
