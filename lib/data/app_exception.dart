// lib/data/app_exception.dart

class AppException implements Exception {
  final String message;
  final String prefix;
  const AppException(this.message, this.prefix);
  @override
  String toString() => '$prefix: $message';
}

class FetchDataException extends AppException {
  FetchDataException([String message = ''])
      : super(message, 'Gagal mengambil data');
}

class BadRequestException extends AppException {
  BadRequestException([String message = ''])
      : super(message, 'Permintaan tidak valid');
}

class UnauthorisedException extends AppException {
  UnauthorisedException([String message = ''])
      : super(message, 'Tidak diizinkan');
}

class InvalidInputException extends AppException {
  InvalidInputException([String message = ''])
      : super(message, 'Input tidak valid');
}
