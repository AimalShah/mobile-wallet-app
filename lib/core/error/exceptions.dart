/// Exceptions thrown by data sources.
///
/// These are caught inside repository implementations and converted into a
/// `Failure` (see `core/error/failure.dart`) before crossing into the domain
/// layer. Domain code must never see an exception (SRS `SI-07`).
library;

/// The server responded, but with a non-2xx status.
class ServerException implements Exception {
  const ServerException({
    required this.statusCode,
    required this.code,
    this.message = 'Something went wrong. Please try again.',
    this.details,
  });

  final int statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  @override
  String toString() => 'ServerException($statusCode, $code): $message';
}

/// The request never reached the server (offline, DNS, timeout).
class NetworkException implements Exception {
  const NetworkException([
    this.message = 'No internet connection.',
  ]);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// The response body could not be parsed into the expected shape.
class CacheException implements Exception {
  const CacheException([
    this.message = 'Stored data is corrupted or missing.',
  ]);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// A local storage (Keychain / Keystore) operation failed.
class StorageException implements Exception {
  const StorageException([
    this.message = 'Secure storage is unavailable.',
  ]);

  final String message;

  @override
  String toString() => 'StorageException: $message';
}
