import '../../domain/entities/user_entity.dart';

/// Wire representation of [UserEntity].
///
/// Serialization is the only reason this class exists; the domain must never
/// import it (SRS `SI-01`).
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phone,
    super.isVerified,
    super.role,
    super.hasTransactionPin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: _readString(json, ['id', 'user_id', '_id']) ?? '',
        fullName:
            _readString(json, ['full_name', 'fullName', 'name']) ?? '',
        email: _readString(json, ['email']) ?? '',
        phone: _readString(json, ['phone', 'phone_number']) ?? '',
        isVerified: _readBool(json, ['is_verified', 'isVerified', 'verified']) ??
            false,
        role: _readString(json, ['role']) ?? 'user',
        hasTransactionPin:
            _readBool(json, ['has_transaction_pin', 'hasTransactionPin']) ??
                false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'is_verified': isVerified,
        'role': role,
        'has_transaction_pin': hasTransactionPin,
      };

  /// Tries each key in turn so the client tolerates minor API drift.
  static String? _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  static bool? _readBool(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      if (value is int) return value == 1;
    }
    return null;
  }
}
