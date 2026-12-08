/// Every route path in the app, in one place.
///
/// Referencing paths as constants means a rename is a single edit and the
/// router, the redirect guard and the screens cannot drift apart.
abstract class Routes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyOtp = '/verify-otp';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String sendMoney = '/send-money';
  static const String addMoney = '/add-money';
  static const String withdraw = '/withdraw';
  static const String cards = '/cards';
  static const String profile = '/profile';

  /// Routes reachable without a session.
  static const List<String> publicRoutes = [
    splash,
    login,
    register,
    verifyOtp,
    forgotPassword,
  ];

  static bool isPublic(String location) => publicRoutes.contains(location);
}
