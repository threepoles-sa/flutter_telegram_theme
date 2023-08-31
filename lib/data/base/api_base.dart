import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:path_provider/path_provider.dart';
import '../repositories/error_handler/app_exceptions.dart';

enum RequestMethod { post, get, delete, put }

class ApiBaseHelper {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://jsonplaceholder.typicode.com/';

  ApiBaseHelper._(String dir) {
    _dio.interceptors.add(DioCacheInterceptor(
        options: CacheOptions(
      store: BackupCacheStore(
          // 40,000,000 byte = 40 MB
          primary: MemCacheStore(maxSize: 40000000, maxEntrySize: 512000),
          secondary: HiveCacheStore(dir)),
      policy: CachePolicy.forceCache,
    )));
  }

  static Future<ApiBaseHelper> instance() async {
    final Directory dir = await getTemporaryDirectory();

    var instance = ApiBaseHelper._(dir.path);
    return instance;
  }

  Future<dynamic> get(String endpoint) async {
    log('Api Get, endpoint $endpoint');

    try {
      return await _request(method: RequestMethod.get, endpoint: endpoint);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
  }

  Future<dynamic> post(String endpoint, dynamic body) async {
    log('Api Post, endpoint $endpoint');

    try {
      return await _request(
          method: RequestMethod.post, endpoint: endpoint, data: body);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
  }

  Future<dynamic> put(String endpoint, dynamic body) async {
    log('Api put, endpoint $endpoint');

    try {
      return await _request(
          method: RequestMethod.put, endpoint: endpoint, data: body);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
  }

  Future<dynamic> delete(String endpoint, dynamic body) async {
    log('Api delete, endpoint $endpoint');

    try {
      return await _request(method: RequestMethod.delete, endpoint: endpoint);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
  }

  FutureOr<Response?> _request({
    required RequestMethod method,
    required String endpoint,
    Map<String, dynamic>? queryParams,
    dynamic data,
  }) async {
    try {
      final response = await _dio.request(_baseUrl + endpoint,
          data: data,
          queryParameters: queryParams,
          options: Options(method: method.name));
      return response;
    } on DioException catch (error) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw (error.requestOptions);
        case DioExceptionType.badResponse:
          switch (error.response?.statusCode) {
            case 400:
              throw BadRequestException(
                  message:
                      error.response?.requestOptions.toString() ?? 'error');
            case 401:
              throw UnauthorizedException(
                  message:
                      error.response?.requestOptions.toString() ?? 'error');
            case 404:
              throw NotFoundException(
                  message:
                      error.response?.requestOptions.toString() ?? 'error');
            case 409:
              throw ConflictException(
                  message:
                      error.response?.requestOptions.toString() ?? 'error');
            case 500:
              throw InternalServerErrorException(
                  message:
                      error.response?.requestOptions.toString() ?? 'error');
          }
          break;
        case DioExceptionType.cancel:
          break;
        case DioExceptionType.connectionError:
        case DioExceptionType.badCertificate:
        case DioExceptionType.unknown:
          throw NoInternetConnection(
              message: error.response?.requestOptions.toString() ?? 'error');
      }
    }
    return null;
  }
}
