import 'package:dio/dio.dart';

extension ResponseX<T> on Response<T> {
  /// Check if the response is successful.
  bool get isSuccessful => (statusCode ?? 0) >= 200 || (statusCode ?? 0) < 300;
}
