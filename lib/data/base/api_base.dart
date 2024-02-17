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

enum RequestMethod { post, get, delete, put }

class ApiBaseHelper {
  final Dio _dio = Dio(
    BaseOptions(
      headers: <String, dynamic>{
        'Accept': 'application/x.salon.v1+json',
        'Content-Type': 'application/json',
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
          policy: CachePolicy.forceCache,
        ),
      ),
    );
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
  }) async {
    logger.d('Api Get, endpoint $endpoint\nqueryParameters: $queryParameters');
    return await _request(
      method: RequestMethod.get,
      endpoint: endpoint,
      queryParams: queryParameters,
    );
  }

  /// POST request
  Future<Response<Map<String, dynamic>>> post({
    required String endpoint,
    body,
  }) async {
    logger.d('Api Post, endpoint $endpoint\nbody: $body');

    return await _request(
      method: RequestMethod.post,
      endpoint: endpoint,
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
        _baseUrl + endpoint,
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
      requestOptions: RequestOptions(path: endpoint),
    );
  }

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
      dioException,
      stackTrace: stackTrace,
    );
    logger.e(
      'Type: ${dioException.type} \nMessage: ${dioException.message}\n${dioException.response}',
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
          message: dioException.response?.data['message'].toString() ??
              _defaultErrorMessage,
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
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
          case 401:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );
            throw UnauthorizedException(
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
          case 404:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.notFound(),
            );
            throw NotFoundException(
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
          case 409:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.alreadyExists(),
            );
            throw ConflictException(
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
          case 500:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );
            throw InternalServerErrorException(
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
          default:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.internalError(),
            );
            throw UnknownException(
              message: dioException.response?.data['message'].toString() ??
                  _defaultErrorMessage,
            );
        }
    }
  }

  /// Close the Dio client
  void close() {
    _dio.close();
  }
}
