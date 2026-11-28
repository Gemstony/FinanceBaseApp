import 'package:dio/dio.dart';

enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  validation,
  server,
  cancelled,
  unexpected,
}

class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.validationErrors = const {},
  });

  final ApiErrorType type;
  final String message;
  final int? statusCode;
  final Map<String, List<String>> validationErrors;

  factory ApiException.fromDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final data = exception.response?.data;
    final serverMessage = _messageFrom(data);

    if (statusCode == 401) {
      return ApiException(
        type: ApiErrorType.unauthorized,
        statusCode: statusCode,
        message: 'Your session has expired. Please sign in again.',
      );
    }

    if (statusCode == 422) {
      return ApiException(
        type: ApiErrorType.validation,
        statusCode: statusCode,
        message: serverMessage ?? 'Please check the submitted information.',
        validationErrors: _validationErrorsFrom(data),
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        type: ApiErrorType.server,
        statusCode: statusCode,
        message: 'The service is temporarily unavailable. Please try again.',
      );
    }

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiException(
        type: ApiErrorType.timeout,
        message: 'The request timed out. Please try again.',
      ),
      DioExceptionType.connectionError => const ApiException(
        type: ApiErrorType.network,
        message: 'Unable to connect. Check your internet connection.',
      ),
      DioExceptionType.cancel => const ApiException(
        type: ApiErrorType.cancelled,
        message: 'The request was cancelled.',
      ),
      _ => ApiException(
        type: ApiErrorType.unexpected,
        statusCode: statusCode,
        message: serverMessage ?? 'An unexpected error occurred.',
      ),
    };
  }

  static String? _messageFrom(Object? data) {
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  static Map<String, List<String>> _validationErrorsFrom(Object? data) {
    if (data is! Map || data['errors'] is! Map) {
      return const {};
    }

    final errors = <String, List<String>>{};
    for (final entry in (data['errors'] as Map).entries) {
      final value = entry.value;
      if (value is String) {
        errors[entry.key.toString()] = [value];
      } else if (value is List) {
        errors[entry.key.toString()] = value.whereType<String>().toList();
      }
    }
    return errors;
  }

  @override
  String toString() => 'ApiException($type): $message';
}
