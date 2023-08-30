import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../repositories/error_handler/app_exceptions.dart';

class ApiBaseHelper {
  final String _dns = 'api.publicapis.org';

  /// Returns a prepared Uri object used to send the request.
  Uri _getUri(String endpoint) {
    return Uri.https(_dns, endpoint);
  }

  /// used to returns response to the repositories the response to
  dynamic _returnResponse(http.Response response) {
    switch (response.statusCode) {
      // 200 = OK, 201 = Created, 202 = Accepted
      case 200 || 201 || 202:
        var responseJson = json.decode(response.body.toString());
        log(responseJson.toString(), name: 'request-success');
        return responseJson;
      case 400:
        throw BadRequestException(message: response.body.toString());
      case 401:
      case 403:
        throw UnauthorizedException(message: response.body.toString());
      case 404:
        throw BadRequestException(message: response.body.toString());
      case 500:
      default:
        log('Unknown error code ${response.statusCode}');
        throw FetchDataException(
          message:
              "Error occurred while Communication with Server with StatusCode : ${response.statusCode}",
        );
    }
  }

  Future<dynamic> get(String endpoint) async {
    log('Api Get, endpoint $endpoint');
    var responseJson;

    try {
      final response = await http.get(_getUri(endpoint));
      responseJson = _returnResponse(response);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
    log("Api get recieved");

    return responseJson;
  }

  Future<dynamic> post(String endpoint, dynamic body) async {
    log('Api Post, endpoint $endpoint');
    var responseJson;

    try {
      final response = await http.post(_getUri(endpoint), body: body);
      responseJson = _returnResponse(response);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
    return responseJson;
  }

  Future<dynamic> put(String endpoint, dynamic body) async {
    log('Api put, endpoint $endpoint');
    var responseJson;

    try {
      final response = await http.put(_getUri(endpoint), body: body);
      responseJson = _returnResponse(response);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
    return responseJson;
  }

  Future<dynamic> delete(String endpoint, dynamic body) async {
    log('Api delete, endpoint $endpoint');
    var responseJson;

    try {
      final response = await http.post(_getUri(endpoint), body: body);
      responseJson = _returnResponse(response);
    } on SocketException {
      throw FetchDataException(
          message: "No Internet connection", url: endpoint);
    }
    return responseJson;
  }
}
