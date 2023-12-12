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
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/global.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum RequestMethod { post, get, delete, put }

class ApiBaseHelper {
  final Dio _dio = Dio();
  final String _baseUrl = Env.apiUrl;

  /// Constructor
  ApiBaseHelper._(String dir) {
    // Add cache interceptor.
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          store: HiveCacheStore(dir),
          policy: CachePolicy.forceCache,
        ),
      ),
    );
  }

  /// Create a singleton instance of ApiBaseHelper
  static Future<ApiBaseHelper> instance() async {
    // Get the temporary directory using the `path_provider` plugin.
    // This is where files from the cache are stored.
    final Directory dir = await getTemporaryDirectory();

    // Create a singleton instance of ApiBaseHelper
    final ApiBaseHelper instance = ApiBaseHelper._(dir.path);
    return instance;
  }

  /// GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    log('Api Get, endpoint $endpoint');
    try {
      return await _request(
        method: RequestMethod.get,
        endpoint: endpoint,
        queryParams: queryParameters,
      );
    } on SocketException {
      throw FetchDataException(
        message: 'No Internet connection',
        url: endpoint,
      );
    }
  }

  /// POST request
  Future<dynamic> post({required String endpoint, body}) async {
    log('Api Post, endpoint $endpoint');
    try {
      return await _request(
        method: RequestMethod.post,
        endpoint: endpoint,
        data: body,
      );
    } on SocketException {
      throw FetchDataException(
        message: 'No Internet connection',
        url: endpoint,
      );
    }
  }

  /// PUT request
  Future<dynamic> put({required String endpoint, body}) async {
    log('Api put, endpoint $endpoint');
    try {
      return await _request(
        method: RequestMethod.put,
        endpoint: endpoint,
        data: body,
      );
    } on SocketException {
      throw FetchDataException(
        message: 'No Internet connection',
        url: endpoint,
      );
    }
  }

  /// DELETE request.
  Future<dynamic> delete({required String endpoint, body}) async {
    log('Api delete, endpoint $endpoint');
    try {
      return await _request(method: RequestMethod.delete, endpoint: endpoint);
    } on SocketException {
      throw FetchDataException(
        message: 'No Internet connection',
        url: endpoint,
      );
    }
  }

  /// Download file.
  /// - [endpoint] is the endpoint to download the file from.
  /// - [savePath] is the path to save the file to.
  /// - [onReceiveProgress] is the callback to be called when the progress of the download changes.
  /// - [queryParameters] is the query parameters to be passed to the endpoint.
  /// - [data] is the data to be passed to the endpoint.
  ///
  /// Returns the response from the server.
  Future<Response?> downloadFile({
    required String endpoint,
    required String savePath,
    required Function(int, int) onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    data,
  }) async {
    logger.t('Api downloadFile, endpoint $endpoint');
    final ISentrySpan transaction = Sentry.startTransaction(
      endpoint,
      'Download file',
      bindToScope: true,
      startTimestamp: DateTime.now(),
      description: 'API request',
    );

    try {
      final Response response = await _dio.download(
        _baseUrl + endpoint,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        data: data,
      );
      return response;
    } on DioException catch (error, stackTrace) {
      await throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return null;
  }

  /// Upload file.
  /// - [endpoint] is the endpoint to upload the file to.
  /// - [file] is the file to be uploaded.
  /// - [onSendProgress] is the callback to be called when the progress of the upload changes.
  /// - [queryParameters] is the query parameters to be passed to the endpoint.
  ///
  /// Returns the response from the server.
  Future<Response?> uploadFile({
    required String endpoint,
    required File file,
    required Function(int, int) onSendProgress,
    Map<String, dynamic>? queryParameters,
  }) async {
    logger.t('Api uploadFile, endpoint $endpoint');
    final ISentrySpan transaction = Sentry.startTransaction(
      endpoint,
      'Upload file',
      bindToScope: true,
      startTimestamp: DateTime.now(),
      description: 'API request',
    );
    try {
      final FormData formData = FormData.fromMap(<String, dynamic>{
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });
      final Response response = await _dio.post(
        _baseUrl + endpoint,
        data: formData,
        onSendProgress: onSendProgress,
        queryParameters: queryParameters,
      );
      return response;
    } on DioException catch (error, stackTrace) {
      await throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return null;
  }

  /// Perform the HTTP request
  FutureOr<Response?> _request({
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
      description: 'API request',
    );
    try {
      final Response response = await _dio.request(
        _baseUrl + endpoint,
        data: data,
        queryParameters: queryParams,
        options: Options(method: method.name),
      );
      await transaction.finish(
        endTimestamp: DateTime.now(),
        status: const SpanStatus.ok(),
      );
      return response;
    } on DioException catch (error, stackTrace) {
      await throwException(
        dioException: error,
        stackTrace: stackTrace,
        transaction: transaction,
      );
    }
    return null;
  }

  /// Throw an exception
  /// - [dioException] is the DioException that was thrown.
  /// - [stackTrace] is the stack trace of the exception.
  /// - [transaction] is the Sentry transaction.
  ///
  /// Returns the error.
  Future<void> throwException({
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
      'Message: ${dioException.message}\n${dioException.response}',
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
        throw TimeoutException(message: dioException.requestOptions.toString());
      case DioExceptionType.badResponse:
        switch (dioException.response?.statusCode) {
          case 400:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.invalidArgument(),
            );
            throw BadRequestException(
              message:
                  dioException.response?.requestOptions.toString() ?? 'error',
            );
          case 401:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );
            throw UnauthorizedException(
              message:
                  dioException.response?.requestOptions.toString() ?? 'error',
            );
          case 404:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.notFound(),
            );
            throw NotFoundException(
              message:
                  dioException.response?.requestOptions.toString() ?? 'error',
            );
          case 409:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.alreadyExists(),
            );
            throw ConflictException(
              message:
                  dioException.response?.requestOptions.toString() ?? 'error',
            );
          case 500:
            await transaction.finish(
              endTimestamp: DateTime.now(),
              status: const SpanStatus.unauthenticated(),
            );
            throw InternalServerErrorException(
              message:
                  dioException.response?.requestOptions.toString() ?? 'error',
            );
        }
        break;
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
          message: dioException.response?.requestOptions.toString() ?? 'error',
        );
    }
  }

  /// Close the Dio client
  void close() {
    _dio.close();
  }
}
