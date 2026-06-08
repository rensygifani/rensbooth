// lib/data/app_exception.dart

class AppException implements Exception {
  final _message;
  final _prefix;
  AppException([this._message, this._prefix]);

  @override
  String toString() => '$_message $_prefix';
}

class FetchDataException extends AppException {
  FetchDataException([String? msg])
      : super(msg, 'Error during communication');
}

class BadRequestException extends AppException {
  BadRequestException([String? msg])
      : super(msg, 'Invalid request!');
}

class UnauthorizedException extends AppException {
  UnauthorizedException([String? msg])
      : super(msg, 'Unauthorized request!');
}

class InvalidInputException extends AppException {
  InvalidInputException([String? msg])
      : super(msg, 'Invalid input!');
}

class NoInternetException extends AppException {
  NoInternetException([String? msg])
      : super(msg, 'No internet connection!');
}
