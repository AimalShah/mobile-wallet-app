import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../error/exceptions.dart';

/// Keychain / Keystore backed storage for session material.
///
/// Access and refresh tokens must never touch `SharedPreferences` — they are
/// plaintext there (SRS `NFR-SEC-03`, `SI-06`).
///
/// flutter_secure_storage v11 encrypts Android values with AES-GCM by
/// default, so no extra Android options are required; iOS items are scoped
/// with a Keychain accessibility class so they survive a background lock.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      throw StorageException('Could not read secure storage: $e');
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      throw StorageException('Could not write secure storage: $e');
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      throw StorageException('Could not delete from secure storage: $e');
    }
  }

  /// Persists a freshly issued token pair.
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    String? userId,
  }) async {
    await write(accessTokenKey, accessToken);
    await write(refreshTokenKey, refreshToken);
    if (userId != null) await write(userIdKey, userId);
  }

  /// Wipes all session material. Called on logout and on refresh failure.
  Future<void> clearSession() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw StorageException('Could not clear secure storage: $e');
    }
  }

  /// True when a usable session exists on disk.
  Future<bool> hasSession() async {
    final token = await read(accessTokenKey);
    return token != null && token.isNotEmpty;
  }
}
