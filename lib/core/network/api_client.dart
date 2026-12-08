import 'package:dio/dio.dart';

import 'api_endpoints.dart';
import 'auth_interceptor.dart';
import '../services/logger/logger_service.dart';
import '../services/storage/secure_storage_service.dart';

/// Configured `dio` client shared by every data source.
///
/// Responsibilities:
///  * attach the bearer token to outgoing requests
///  * transparently refresh an expired access token and replay the request
///  * map transport failures to typed exceptions
///  * never log secrets (SRS `NFR-SEC-08`)
class ApiClient {
  ApiClient({
    required SecureStorageService storage,
    String? baseUrl,
    LoggerService? logger,
  }) : _storage = storage {
    _logger = logger ?? const LoggerService('ApiClient');

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(storage: storage, dio: _dio, logger: _logger),
    );
  }

  final SecureStorageService _storage;
  late final Dio _dio;
  late final LoggerService _logger;

  /// The underlying client, for data sources that need raw access.
  Dio get dio => _dio;

  SecureStorageService get storage => _storage;
}
