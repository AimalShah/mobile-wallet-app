import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../models/wallet_model.dart';

/// Wallet HTTP calls.
class WalletRemoteDataSource {
  WalletRemoteDataSource({required this.client});

  final ApiClient client;

  Dio get _dio => client.dio;

  Future<WalletModel> getWallet() async {
    final data = await _get(ApiEndpoints.wallet);
    return WalletModel.fromJson(data);
  }

  Future<WalletModel> lookupRecipient(String query) async {
    final isPhone = RegExp(r'^(?:\+92|0)?\d{7,15}$').hasMatch(query);

    final data = await _get(
      ApiEndpoints.walletLookup,
      isPhone ? {'phone': query} : {'ref': query},
    );
    return WalletModel.fromJson(data);
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: query,
        options: Options(extra: {'skipAuth': false}),
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const CacheException('Unexpected response shape from server.');
      }
      final data = body['data'];
      return data is Map<String, dynamic> ? data : body;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
