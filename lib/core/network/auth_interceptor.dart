import 'package:dio/dio.dart';

import '../services/logger/logger_service.dart';
import '../services/storage/secure_storage_service.dart';
import 'api_endpoints.dart';
import '../error/exceptions.dart';

/// Attaches the access token, and on a 401 performs a single refresh-and-replay.
///
/// Refresh tokens are rotated server-side; reuse of a revoked token invalidates
/// the whole family (SRS `FR-AUTH-09`). A concurrent 401 storm is collapsed so
/// only one refresh request is in flight at a time.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.storage,
    required this.dio,
    required this.logger,
  });

  final SecureStorageService storage;
  final Dio dio;
  final LoggerService logger;

  /// Guards against a refresh being triggered by many parallel 401s.
  Future<void>? _refreshInFlight;

  static const _retryFlag = 'auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra['skipAuth'] as bool? ?? false;

    if (!skipAuth) {
      final token = await storage.read(SecureStorageService.accessTokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final isExpired = response?.statusCode == 401;

    if (!isExpired ||
        err.requestOptions.extra[_retryFlag] == true ||
        _isAuthPath(err.requestOptions.path)) {
      handler.next(err);
      return;
    }

    try {
      await _refreshOnce();

      final replayed = await _replay(err.requestOptions);
      handler.resolve(replayed);
    } on ServerException catch (e) {
      // Refresh failed — the session is genuinely dead.
      await storage.clearSession();
      handler.next(
        err.copyWith(
          response: Response(
            requestOptions: err.requestOptions,
            statusCode: e.statusCode,
            data: {'error': {'code': e.code, 'message': e.message}},
          ),
        ),
      );
    } catch (e) {
      logger.warn('Token refresh failed: $e');
      handler.next(err);
    }
  }

  bool _isAuthPath(String path) =>
      path.contains('/auth/login') ||
      path.contains('/auth/register') ||
      path.contains('/auth/refresh') ||
      path.contains('/auth/otp');

  /// Collapses concurrent refresh attempts into one shared future.
  Future<void> _refreshOnce() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<void> _performRefresh() async {
    final refreshToken = await storage.read(SecureStorageService.refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ServerException(
        statusCode: 401,
        code: 'TOKEN_EXPIRED',
        message: 'Your session expired. Please sign in again.',
      );
    }

    logger.debug('Refreshing access token');

    // Bypass this interceptor to avoid infinite recursion.
    final response = await dio.post<dynamic>(
      ApiEndpoints.refresh,
      data: {'refresh_token': refreshToken},
      options: Options(extra: {'skipAuth': true}),
    );

    final data = response.data as Map<String, dynamic>;
    final payload = (data['data'] ?? data) as Map<String, dynamic>;

    final access = payload['access_token'] as String?;
    final refresh = payload['refresh_token'] as String? ?? refreshToken;

    if (access == null || access.isEmpty) {
      throw const ServerException(
        statusCode: 401,
        code: 'TOKEN_EXPIRED',
        message: 'Your session expired. Please sign in again.',
      );
    }

    await storage.saveSession(accessToken: access, refreshToken: refresh);
  }

  Future<Response<dynamic>> _replay(RequestOptions options) {
    final retried = options;
    retried.extra[_retryFlag] = true;

    return dio.request<dynamic>(
      retried.path,
      data: retried.data,
      queryParameters: retried.queryParameters,
      options: Options(
        headers: retried.headers,
        method: retried.method,
        extra: retried.extra,
      ),
    );
  }
}
