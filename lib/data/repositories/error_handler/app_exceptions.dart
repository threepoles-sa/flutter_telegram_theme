class ApiException implements Exception {
  String message;
  String prefix;
  String? url;

  ApiException(
    this.message,
    this.prefix,
    this.url,
  );
}

class BadRequestException extends ApiException {
  BadRequestException({required String message, String? url})
      : super(message, "Bad Request", url);
}

class FetchDataException extends ApiException {
  FetchDataException({required String message, String? url})
      : super(message, "Unable  to  process", url);
}

class ApiNotRespondingException extends ApiException {
  ApiNotRespondingException({required String message, String? url})
      : super(message, 'Api is not responding', url);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({required String message, String? url})
      : super(message, "unauthorized exception  request", url);
}

class NoInternetConnection extends ApiException {
  NoInternetConnection({required String message, String? url})
      : super(message, "No Internet Connection", url);
}

class NotFoundException extends ApiException {
  NotFoundException({required String message, String? url})
      : super(message, "No Internet Connection", url);
}

class ConflictException extends ApiException {
  ConflictException({required String message, String? url})
      : super(message, "No Internet Connection", url);
}

class InternalServerErrorException extends ApiException {
  InternalServerErrorException({required String message, String? url})
      : super(message, "No Internet Connection", url);
}

class TimeoutException extends ApiException {
  TimeoutException({required String message, String? url})
      : super(message, "Timeout Exception", url);
}
