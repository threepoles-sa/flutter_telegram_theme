import 'package:dio/dio.dart';

extension ResponseX<T> on Response<T> {

  /// Check if the response is successful.
  bool get isSuccessful =>
      statusCode == 200 ||
      statusCode == 201 ||
      statusCode == 202 ||
      statusCode == 203 ||
      statusCode == 204 ||
      statusCode == 205 ||
      statusCode == 206 ||
      statusCode == 207 ||
      statusCode == 208 ||
      statusCode == 226;
}
