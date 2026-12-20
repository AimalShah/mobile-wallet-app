import 'package:flutter/material.dart';

/// Colour palette for the wallet.
///
/// A single, deliberately small set of tokens. Widgets reference these —
/// never `Colors.blue` or raw hex values (SRS `SI-08`).
abstract class AppColors {
  // ── Brand ────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0B7A5C);
  static const Color primaryDark = Color(0xFF065F46);
  static const Color primaryLight = Color(0xFFD1FAE5);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFF1E293B);

  // ── Semantic ─────────────────────────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color successContainer = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerContainer = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0369A1);
  static const Color infoContainer = Color(0xFFE0F2FE);

  // ── Neutrals ─────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color surfaceInput = Color(0xFFF5F7F6);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Dark palette ─────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceElevated = Color(0xFF1F2937);
  static const Color darkBorder = Color(0xFF273449);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  /// Amount that is money in, versus money out.
  static Color directionColor({required bool isIncoming}) =>
      isIncoming ? success : textPrimary;

  /// Status colour used by transaction badges.
  static Color statusColor(String status) => switch (status) {
        'success' => success,
        'pending' => warning,
        'failed' => danger,
        _ => textSecondary,
      };
}
