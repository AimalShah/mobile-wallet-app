/// Single source of truth for every API path and the base URL.
///
/// Keeping paths in one place means the OpenAPI spec, the interceptor and the
/// data sources cannot drift apart (SRS §3.1.2, `NFR-MAINT-05`).
abstract class ApiEndpoints {
  /// Overridable at build time:
  ///
  /// ```sh
  /// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1
  /// ```
  ///
  /// `10.0.2.2` is the Android emulator's alias for the host machine; use
  /// `localhost` for the iOS simulator and a LAN IP for a physical device.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  // ── Auth ─────────────────────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String otpRequest = '/auth/otp/request';
  static const String otpVerify = '/auth/otp/verify';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String passwordForgot = '/auth/password/forgot';
  static const String passwordReset = '/auth/password/reset';
  static const String passwordChange = '/auth/password/change';
  static const String pinSet = '/auth/pin/set';
  static const String pinValidate = '/auth/pin/validate';

  // ── Profile ──────────────────────────────────────────────────────────
  static const String me = '/me';

  // ── Wallet ───────────────────────────────────────────────────────────
  static const String wallet = '/wallet';
  static const String walletLimits = '/wallet/limits';

  /// Recipient preview before a transfer is committed.
  static const String walletLookup = '/wallet/lookup';

  // ── Money movement ───────────────────────────────────────────────────
  static const String transfers = '/transfers';
  static const String deposits = '/deposits';
  static const String withdrawals = '/withdrawals';

  // ── Transactions ─────────────────────────────────────────────────────
  static const String transactions = '/transactions';

  static String transactionByReference(String ref) => '/transactions/$ref';
  static String receipt(String ref) => '/transactions/$ref/receipt';

  // ── Cards ────────────────────────────────────────────────────────────
  static const String cards = '/cards';
  static String card(String id) => '/cards/$id';
  static String cardPayment(String id) => '/cards/$id/pay';
  static String cardTransactions(String id) => '/cards/$id/transactions';

  // ── QR ───────────────────────────────────────────────────────────────
  static const String qr = '/qr';
  static const String qrScan = '/qr/scan';

  // ── Notifications ────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static String notificationRead(String id) => '/notifications/$id/read';

  // ── Admin ────────────────────────────────────────────────────────────
  static const String adminMetrics = '/admin/metrics';
  static const String adminUsers = '/admin/users';
  static const String adminAuditLogs = '/admin/audit-logs';
  static String adminUser(String id) => '/admin/users/$id';
  static String adminTransaction(String id) => '/admin/transactions/$id';
  static String adminSimulation(String scenario) =>
      '/admin/simulation/$scenario';

  /// Header carrying the client-generated idempotency token.
  static const String idempotencyKeyHeader = 'Idempotency-Key';
}
