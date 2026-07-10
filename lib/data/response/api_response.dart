// lib/data/response/api_response.dart
import 'package:rensbooth/data/response/status.dart';

class ApiResponse<T> {
  final Status status;
  final T? data;
  final String? message;

  const ApiResponse._({required this.status, this.data, this.message});

  factory ApiResponse.notStarted() =>
      const ApiResponse._(status: Status.notStarted);
  factory ApiResponse.loading() =>
      const ApiResponse._(status: Status.loading);
  factory ApiResponse.completed(T data) =>
      ApiResponse._(status: Status.completed, data: data);
  factory ApiResponse.error(String message) =>
      ApiResponse._(status: Status.error, message: message);
}
