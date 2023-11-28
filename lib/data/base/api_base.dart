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

  ApiBaseHelper._(String dir) {
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          store: HiveCacheStore(dir),
          policy: CachePolicy.forceCache,
        ),
      ),
    );
  }

  static Future<ApiBaseHelper> instance() async {
    final Directory dir = await getTemporaryDirectory();

    ApiBaseHelper instance = ApiBaseHelper._(dir.path);
    return instance;
  }

  Future<dynamic> get(String endpoint) async {
    log('Api Get, endpoint $endpoint');

    try {
      return await _request(method: RequestMethod.get, endpoint: endpoint);
    } on SocketException {
      throw FetchDataException(
        message: "No Internet connection",
        url: endpoint,
      );
    }
  }

  Future<dynamic> post(String endpoint, body) async {
    log('Api Post, endpoint $endpoint');

    try {
      return await _request(
        method: RequestMethod.post,
        endpoint: endpoint,
        data: body,
      );
    } on SocketException {
      throw FetchDataException(
        message: "No Internet connection",
        url: endpoint,
      );
    }
  }

  Future<dynamic> put(String endpoint, body) async {
    log('Api put, endpoint $endpoint');

    try {
      return await _request(
        method: RequestMethod.put,
        endpoint: endpoint,
        data: body,
      );
    } on SocketException {
      throw FetchDataException(
        message: "No Internet connection",
        url: endpoint,
      );
    }
  }

  Future<dynamic> delete(String endpoint, body) async {
    log('Api delete, endpoint $endpoint');

    try {
      return await _request(method: RequestMethod.delete, endpoint: endpoint);
    } on SocketException {
      throw FetchDataException(
        message: "No Internet connection",
        url: endpoint,
      );
    }
  }

  FutureOr<Response?> _request({
    required RequestMethod method,
    required String endpoint,
    Map<String, dynamic>? queryParams,
    data,
  }) async {
    final Hub hub = Sentry.clone();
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
      await hub.captureException(
        error,
        stackTrace: stackTrace,
      );

      logger.e(
        'Message: ${error.message}\n${error.response}',
        error: error,
        stackTrace: stackTrace,
      );
      // transaction.finish(endTimestamp: DateTime.now());

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw TimeoutException(message: error.requestOptions.toString());
        case DioExceptionType.badResponse:
          switch (error.response?.statusCode) {
            case 400:
              await transaction.finish(
                endTimestamp: DateTime.now(),
                status: const SpanStatus.invalidArgument(),
              );
              throw BadRequestException(
                message: error.response?.requestOptions.toString() ?? 'error',
              );

            case 401:
              await transaction.finish(
                endTimestamp: DateTime.now(),
                status: const SpanStatus.unauthenticated(),
              );
              throw UnauthorizedException(
                message: error.response?.requestOptions.toString() ?? 'error',
              );

            case 404:
              await transaction.finish(
                endTimestamp: DateTime.now(),
                status: const SpanStatus.notFound(),
              );
              throw NotFoundException(
                message: error.response?.requestOptions.toString() ?? 'error',
              );

            case 409:
              await transaction.finish(
                endTimestamp: DateTime.now(),
                status: const SpanStatus.alreadyExists(),
              );
              throw ConflictException(
                message: error.response?.requestOptions.toString() ?? 'error',
              );

            case 500:
              await transaction.finish(
                endTimestamp: DateTime.now(),
                status: const SpanStatus.unauthenticated(),
              );
              throw InternalServerErrorException(
                message: error.response?.requestOptions.toString() ?? 'error',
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
            message: error.response?.requestOptions.toString() ?? 'error',
          );
      }
    }
    return null;
  }
}
