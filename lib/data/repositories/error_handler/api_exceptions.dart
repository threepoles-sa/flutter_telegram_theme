/// Api Exceptions class to handle all the exceptions that can occur in the API requests.
///
class ApiException implements Exception {
  /// The error message.
  String message;

  /// The error status code.
  String? statusCode;

  /// The error url.
  String? url;

  ApiException(
    this.message,
    this.statusCode,
    this.url,
  );
}

class BadRequestException extends ApiException {
  BadRequestException({required String message, String? url})
      : super(message, 'Bad Request', url);
}

class FetchDataException extends ApiException {
  FetchDataException({required String message, String? url})
      : super(message, 'Unable  to  process', url);
}

class ApiNotRespondingException extends ApiException {
  ApiNotRespondingException({required String message, String? url})
      : super(message, 'Api is not responding', url);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({required String message, String? url})
      : super(message, 'unauthorized exception  request', url);
}

class NoInternetConnection extends ApiException {
  NoInternetConnection({required String message, String? url})
      : super(message, 'No Internet Connection', url);
}

class NotFoundException extends ApiException {
  NotFoundException({required String message, String? url})
      : super(message, 'Not founded exception', url);
}

class ConflictException extends ApiException {
  ConflictException({required String message, String? url})
      : super(message, 'Conflict Connection', url);
}

class InternalServerErrorException extends ApiException {
  InternalServerErrorException({required String message, String? url})
      : super(message, 'Internal Server Error', url);
}

class TimeoutException extends ApiException {
  TimeoutException({required String message, String? url})
      : super(message, 'Timeout Exception', url);
}

class PayloadTooLargeException extends ApiException {
  PayloadTooLargeException({required String message, String? url})
      : super(message, 'Payload Too Large', url);
}

class UnknownException extends ApiException {
  UnknownException({required String message, String? url})
      : super(message, 'Unknown Exception', url);
}
