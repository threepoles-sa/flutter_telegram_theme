/// This is a Dart code file named api_base.dart.
/// It contains a class ApiBaseHelper that provides methods for making HTTP requests using the Dio library.
/// The class has methods for performing GET, POST, PUT, and DELETE requests.
/// It also includes error handling for different types of exceptions that may occur during the requests.
/// The ApiBaseHelper class uses the DioCacheInterceptor library for caching responses and the Sentry library for error tracking.
/// The code is organized into different methods for each type of request, making it easy to use and maintain.
/// The ApiBaseHelper class is used by the ApiHelper class, which is used by the Repository class.
///
library;

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum RequestMethod { post, get, delete, put, patch }

class ApiBaseHelper {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Env.apiUrl,
      headers: <String, String>{
        // 'Content-Type': 'multipart/form-data',
        'Accept': 'application/x.salon.v1+json',
        'Connection': 'keep-alive',
        'Authorization': 'Bearer ',
      },
    ),
  );
  final String _baseUrl = Env.apiUrl;

  final String _defaultErrorMessage = LocaleKeys.error_happend.tr();

  /// Update the token to be used for authentication.
  /// - [token] is the token to be used for authentication.
  void updateToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Remove the token from the headers.
  /// This is used when the user logs out.
  void removeToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Constructor
  ApiBaseHelper._(String? dir) {
    // Add cache interceptor.
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          store: kIsWeb ? MemCacheStore() : HiveCacheStore(dir),
          policy: CachePolicy.request,
        ),
      ),
    );

    // _dio.options.baseUrl = _baseUrl;
    // _dio.options.headers['Content-Type'] = 'application/json';
    // _dio.options.headers['Accept-Encoding'] = 'gzip, deflate, br';
    // _dio.options.headers['Content-Type'] = 'multipart/form-data';
    // _dio.options.headers['Accept'] = 'application/x.salon.v1+json;';
    // _dio.options.headers['Connection'] = 'keep-alive';
    // _dio.options.headers['Authorization'] = 'Bearer';
  }

  /// Create a singleton instance of ApiBaseHelper
  static Future<ApiBaseHelper> instance() async {
    // Get the temporary directory using the `path_provider` plugin.
    // This is where files from the cache are stored.
    final Directory? dir = kIsWeb ? null : await getTemporaryDirectory();

    // Create a singleton instance of ApiBaseHelper
    final ApiBaseHelper instance = ApiBaseHelper._(dir?.path);
    return instance;
  }

  /// Create a singleton instance of ApiBaseHelper with no cache.
  ApiBaseHelper.light();

  /// GET request
  Future<Response<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
  }) async {
    logger.d('Api Get, endpoint $endpoint\nqueryParameters: $queryParameters');
    return await _request(
      method: RequestMethod.get,
      endpoint: endpoint,
      queryParams: queryParameters,
      data: data,
    );
  }

  /// POST request
  Future<Response<Map<String, dynamic>>> post({
    required String endpoint,
    queryParameters,
    body,
  }) async {
    logger.d('Api Post, endpoint $endpoint\nbody: $body');

    final Response<Map<String, dynamic>> response = await _request(
      method: RequestMethod.post,
      endpoint: endpoint,
      queryParams: queryParameters,
      data: body,
    );

    return response;
  }

  /// PATCH request
  Future<Response<Map<String, dynamic>>> patch({
    required String endpoint,
    queryParameters,
    body,
  }) async {
    logger.d('Api Patch, endpoint $endpoint\nbody: $body');
    return await _request(
      method: RequestMethod.patch,
      endpoint: endpoint,
      queryParams: queryParameters,
      data: body,
    );
  }

  /// PUT request
  Future<Response<Map<String, dynamic>>> put({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    body,
  }) async {
    logger.d('Api put, endpoint $endpoint\nbody: $body');
    return await _request(
      method: RequestMethod.put,
      endpoint: endpoint,
      queryParams: queryParameters,
      data: body,
    );
  }

  /// DELETE request.
  Future<Response<Map<String, dynamic>>> delete({
    required String endpoint,
    body,
  }) async {
    logger.d('Api delete, endpoint $endpoint\nbody: $body');
    return await _request(
      method: RequestMethod.delete,
      endpoint: endpoint,
      data: body,
    );
  }

  /// Download file.
  /// - [endpoint] is the endpoint to download the file from.
  /// - [savePath] is the path to save the file to.
  /// - [onReceiveProgress] is the callback to be called when the progress of the download changes.
  /// - [queryParameters] is the query parameters to be passed to the endpoint.
  /// - [data] is the data to be passed to the endpoint.
  ///
  /// Returns the response from the server.
  Future<Response<dynamic>?> downloadFile({
    required String savePath,
    required Function(int, int) onReceiveProgress,
    String? endpoint,
    String? url,
    Map<String, dynamic>? queryParameters,
    data,
  }) async {
    // If the endpoint is null, use the url, and if the url is null, throw an error.
    if (endpoint == null && url == null) {
      throw ArgumentError.notNull('endpoint');
    }

    logger.t('Api downloadFile, endpoint ${endpoint ?? url}');
    final ISentrySpan transaction = Sentry.startTransaction(
      endpoint ?? url!,
      'Download file',
      bindToScope: true,
      startTimestamp: DateTime.now(),
      description: 'API request',
    );

    try {
      final Response<dynamic> response = await Dio().download(
        endpoint != null ? (_baseUrl + endpoint) : url!,
        savePath,
        deleteOnError: true,
        options: Options(
          method: RequestMethod.get.name,
          responseType: ResponseType.bytes,
        ),
        onReceiveProgress: onReceiveProgress,
        // queryParameters: queryParameters,
        // data: data,
      );
      return response;
    } on DioException catch (error, stackTrace) {
      await _throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return null;
  }

  /// Perform an HTTP request with custom API.
  Future<Response<Map<String, dynamic>>> requestCustom({
    required RequestMethod method,
    required String url,
    Map<String, dynamic>? queryParams,
    data,
  }) async {
    final ISentrySpan transaction = Sentry.startTransaction(
      url,
      method.name,
      bindToScope: true,
      startTimestamp: DateTime.now(),
      description: 'API request',
    );
    try {
      final Response<Map<String, dynamic>> response = await _dio.request(
        url,
        data: data,
        queryParameters: queryParams,
        options: Options(
          method: method.name,
        ),
      );

      await transaction.finish(
        endTimestamp: DateTime.now(),
        status: const SpanStatus.ok(),
      );
      return response;
    } on DioException catch (error, stackTrace) {
      await _throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: url),
    );
  }

  /// Perform an HTTP request with the app API server.
  FutureOr<Response<Map<String, dynamic>>> _request({
    required RequestMethod method,
    required String endpoint,
    Map<String, dynamic>? queryParams,
    data,
  }) async {
    final ISentrySpan transaction = Sentry.startTransaction(
      endpoint,
      method.name,
      bindToScope: true,
      startTimestamp: DateTime.now(),
      description: 'API request $endpoint',
    );
    try {
      final Response<Map<String, dynamic>> response = await _dio.request(
        endpoint,
        data: data,
        queryParameters: queryParams,
        options: Options(
          method: method.name,
          responseType: ResponseType.json,
        ),
      );

      await transaction.finish(
        endTimestamp: DateTime.now(),
        status: const SpanStatus.ok(),
      );
      return response;
    } on DioException catch (error, stackTrace) {
      logger.e(
        'Endpoint: $endpoint\nData: $data\n',
        error: error,
        stackTrace: stackTrace,
      );

      // If the error is a unauthorized exception, try to refresh the token.
      // Then retry the request.
      // TODO: Uncomment this code when the refresh token is implemented.
      // if (error.response?.statusCode == 401 ||
      //     error.type == DioExceptionType.unknown) {
      //   // Refresh token
      //   if (GetIt.I.isRegistered<AppServices>()) {
      //     final AppServices appServices = GetIt.I<AppServices>();
      //     if (appServices.authSettings?.getActiveUser?.isAbleToRefresh ??
      //         false) {
      //       // Close old token
      //       await appServices.refreshToken(token: null);
      //
      //       // Refresh token
      //       final UserRepository userRepo =
      //           UserRepository(apiBaseHelper: this, salonId: '', userId: '');
      //       return await userRepo.refreshToken().then(
      //             (Either<ApiException, String> value) => value.fold(
      //               (ApiException l) {
      //                 logger.e('Error refreshing token: ${l.message}');
      //                 throw UnauthorizedException(
      //                   message: l.message,
      //                 );
      //               },
      //               (String r) async {
      //                 logger.i('Token refreshed successfully: $r');
      //                 // Update the token
      //                 await appServices.refreshToken(token: r);
      //
      //                 // Retry the request
      //                 return _dio.request(
      //                   error.requestOptions.path,
      //                   data: error.requestOptions.data,
      //                   queryParameters: error.requestOptions.queryParameters,
      //                   options: Options(
      //                     method: error.requestOptions.method,
      //                     responseType: ResponseType.json,
      //                   ),
      //                 );
      //               },
      //             ),
      //           );
      //     }
      //   }
      // }

      await _throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: endpoint),
    );
  }

  /// Refresh the token.
  // Future<void> _refreshToken({
  //   required DioException dioException,
  // }) async {
  //   // Refresh token
  //   if (GetIt.I.isRegistered<AppServices>()) {
  //     final AppServices appServices = GetIt.I<AppServices>();
  //     if (appServices.authSettings?.getActiveUser?.isAbleToRefresh ?? false) {
  //       // Close old token
  //       await appServices.refreshToken(token: null);
  //
  //       // Refresh token
  //       final UserRepository userRepo =
  //           UserRepository(apiBaseHelper: this, salonId: '', userId: '');
  //       await userRepo.refreshToken().then(
  //             (Either<ApiException, String> value) => value.fold(
  //               (ApiException l) {
  //                 logger.e('Error refreshing token: ${l.message}');
  //                 throw UnauthorizedException(
  //                   message: l.message,
  //                 );
  //               },
  //               (String r) async {
  //                 logger.i('Token refreshed successfully: $r');
  //                 // Update the token
  //                 await appServices.refreshToken(token: r);
  //
  //                 // Retry the request
  //                 await _dio.request(
  //                   dioException.requestOptions.path,
  //                   data: dioException.requestOptions.data,
  //                   queryParameters:
  //                       dioException.requestOptions.queryParameters,
  //                   options: Options(
  //                     method: dioException.requestOptions.method,
  //                     responseType: ResponseType.json,
  //                   ),
  //                 );
  //               },
  //             ),
  //           );
  //     }
  //   }
  // }

  /// Throw an exception
  /// - [dioException] is the DioException that was thrown.
  /// - [stackTrace] is the stack trace of the exception.
  /// - [transaction] is the Sentry transaction.
  ///
  /// Returns the error.
  Future<void> _throwException({
    required DioException dioException,
    required StackTrace stackTrace,
    required ISentrySpan transaction,
  }) async {
    final Hub hub = Sentry.clone();
    await hub.captureException(
      <String, dynamic>{
        'message': dioException.message,
        'endpoint': dioException.requestOptions.path,
        'method': dioException.requestOptions.method,
        'exceptionType': dioException.type,
        'requestData': dioException.response?.data,
      },
      stackTrace: stackTrace,
    );
    logger.e(
      'Type: ${dioException.type} \nCode: ${dioException.response?.statusCode}\nMessage: ${dioException.message}\nstatusMessage: ${dioException.response?.statusMessage}\n${dioException.response}',
      error: dioException,
      stackTrace: stackTrace,
    );
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        await transaction.finish(
          endTimestamp: DateTime.now(),
          status: const SpanStatus.deadlineExceeded(),
        );
        throw TimeoutException(
          message: getErrorMessage(dioException),
        );
      case DioExceptionType.cancel:
        break;
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        await transaction.finish(
          endTimestamp: DateTime.now(),
          status: const SpanStatus.internalError(),
        );
        // Try to refresh the token
        // await _refreshToken(dioException: dioException);

        throw NoInternetConnection(
          message: LocaleKeys.there_is_no_internet_connection.tr(),
        );
      case DioExceptionType.badResponse:
        switch (dioException.response?.statusCode) {
          case 400:
          case 422:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.invalidArgument(),
            );
            throw BadRequestException(
              message: getErrorMessage(dioException),
            );
          case 401:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );

            // Try to refresh the token
            // await _refreshToken(dioException: dioException);

            throw UnauthorizedException(
              message: getErrorMessage(dioException),
            );
          case 404:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.notFound(),
            );
            throw NotFoundException(
              message: getErrorMessage(dioException),
            );
          case 409:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.alreadyExists(),
            );
            throw ConflictException(
              message: getErrorMessage(dioException),
            );
          case 413:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.resourceExhausted(),
            );
            throw PayloadTooLargeException(
              message:
                  dioException.response?.statusMessage ?? _defaultErrorMessage,
            );
          case 500:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );
            throw InternalServerErrorException(
              message: getErrorMessage(dioException),
            );
          default:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.internalError(),
            );
            throw UnknownException(
              message: getErrorMessage(dioException),
            );
        }
    }
  }

  /// Get the error message from the response.
  /// - [dioException] is the DioException that was thrown.
  String getErrorMessage(DioException dioException) =>
      dioException.response?.data is String?
          ? dioException.response?.data
          : dioException.response?.data?['message']?.toString() ??
              _defaultErrorMessage;

  /// Close the Dio client
  void close() {
    _dio.close();
  }
}
