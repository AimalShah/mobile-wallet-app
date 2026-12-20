import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../models/user_model.dart';

/// All authentication HTTP calls live here — the only place that knows about
/// URLs and JSON shapes for this feature.
class AuthRemoteDataSource {
  AuthRemoteDataSource({required this.client});

  final ApiClient client;

  Dio get _dio => client.dio;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _post(ApiEndpoints.login, {
      'email': email,
      'password': password,
    });
    await _persistSession(data);
    return UserModel.fromJson(data);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await _post(ApiEndpoints.register, {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return UserModel.fromJson(data);
  }

  Future<UserModel> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final data = await _post(ApiEndpoints.otpVerify, {
      'phone': phone,
      'code': code,
    });
    await _persistSession(data);
    return UserModel.fromJson(data);
  }

  Future<void> resendOtp({required String phone}) async {
    await _post(ApiEndpoints.otpRequest, {'phone': phone}, expectData: false);
  }

  Future<void> logout() async {
    try {
      await _dio.post(
        ApiEndpoints.logout,
        options: Options(extra: {'skipAuth': false}),
      );
    } on DioException catch (e) {
      // A dead session on the way out is not an error worth surfacing —
      // local cleanup still has to happen.
      if (e.response?.statusCode == 401) return;
      rethrow;
    } finally {
      await client.storage.clearSession();
    }
  }

  Future<bool> hasSession() => client.storage.hasSession();

  // ── Internals ────────────────────────────────────────────────────────

  /// Posts [body] and unwraps the standard `{ "data": ... }` envelope.
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool skipAuth = false,
    bool expectData = true,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: body,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return _unwrap(response.data, expectData: expectData);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Map<String, dynamic> _unwrap(dynamic body, {required bool expectData}) {
    if (body is! Map<String, dynamic>) {
      if (!expectData) return const <String, dynamic>{};
      throw const CacheException('Unexpected response shape from server.');
    }
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    if (!expectData) return body;
    return body;
  }

  Future<void> _persistSession(Map<String, dynamic> data) async {
    final access = data['access_token'] as String?;
    final refresh = data['refresh_token'] as String?;

    if (access == null || refresh == null) {
      throw const ServerException(
        statusCode: 500,
        code: 'INTERNAL_ERROR',
        message: 'Sign-in succeeded but no session was returned.',
      );
    }

    await client.storage.saveSession(
      accessToken: access,
      refreshToken: refresh,
      userId: UserModel.fromJson(data).id,
    );
  }
}
