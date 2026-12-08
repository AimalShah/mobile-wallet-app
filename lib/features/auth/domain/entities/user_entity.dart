import 'package:equatable/equatable.dart';

/// The authenticated user as the domain understands it.
///
/// Deliberately free of JSON, HTTP and Flutter concerns — the data layer maps
/// wire payloads into this, the presentation layer renders it.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.isVerified = false,
    this.role = 'user',
    this.hasTransactionPin = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;

  /// Phone number verified via OTP — required before the wallet activates.
  final bool isVerified;

  /// `user` or `admin`.
  final String role;

  /// Whether a transaction PIN has been set (needed before any transfer).
  final bool hasTransactionPin;

  bool get isAdmin => role == 'admin';

  UserEntity copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    bool? isVerified,
    String? role,
    bool? hasTransactionPin,
  }) =>
      UserEntity(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        isVerified: isVerified ?? this.isVerified,
        role: role ?? this.role,
        hasTransactionPin: hasTransactionPin ?? this.hasTransactionPin,
      );

  @override
  List<Object?> get props =>
      [id, fullName, email, phone, isVerified, role, hasTransactionPin];
}
