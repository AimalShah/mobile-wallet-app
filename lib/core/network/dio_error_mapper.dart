import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Translates a `dio` transport error into a typed exception.
///
/// Shared by every feature's data source, so it lives in `core/` rather than
/// being borrowed across features (which would create a hidden coupling).
///
/// Callers catch the result and fold it into a `Failure`:
/// ```dart
/// on DioException catch (e) => throw mapDioException(e);
/// ```
///
/// Only the transport shape is inspected here — never a response body's
/// business meaning.
ServerException mapDioException(DioException e) {
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.connectionError) {
    throw const NetworkException();
  }

  final response = e.response;
  if (response == null) {
    throw const NetworkException();
  }

  final data = response.data;
  var code = 'INTERNAL_ERROR';
  String? message;

  if (data is Map<String, dynamic>) {
    final error = data['error'];
    if (error is Map<String, dynamic>) {
      code = (error['code'] as String?) ?? code;
      message = error['message'] as String?;
    } else {
      code = (data['code'] as String?) ?? code;
      message = data['message'] as String?;
    }
  }

  return ServerException(
    statusCode: response.statusCode ?? 500,
    code: code,
    message: message ?? 'Something went wrong. Please try again.',
  );
}
