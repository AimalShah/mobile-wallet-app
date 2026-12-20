import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/check_session.dart';
import 'domain/usecases/login_user.dart';
import 'domain/usecases/logout_user.dart';
import 'domain/usecases/register_user.dart';
import 'domain/usecases/resend_otp.dart';
import 'domain/usecases/verify_otp.dart';
import 'presentation/providers/auth_provider.dart';

/// Dependency registration for the auth feature.
///
/// Registration runs bottom-up: data source → repository → use case →
/// provider. Use cases and repositories are lazy singletons (stateless and
/// shareable); providers are **factories** so each screen visit gets a fresh
/// ViewModel that is disposed on navigation (SRS `SI-03`, `SI-04`).
class AuthDi {
  const AuthDi();

  Future<void> init() async {
    final getIt = GetIt.instance;

    // ── Data ────────────────────────────────────────────────────────────
    getIt.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(client: getIt<ApiClient>()),
    );

    // ── Domain (contracts bound to implementations) ─────────────────────
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: getIt()),
    );

    // ── Use cases ───────────────────────────────────────────────────────
    getIt.registerLazySingleton<LoginUser>(() => LoginUser(getIt()));
    getIt.registerLazySingleton<RegisterUser>(() => RegisterUser(getIt()));
    getIt.registerLazySingleton<VerifyOtp>(() => VerifyOtp(getIt()));
    getIt.registerLazySingleton<ResendOtp>(() => ResendOtp(getIt()));
    getIt.registerLazySingleton<LogoutUser>(() => LogoutUser(getIt()));
    getIt.registerLazySingleton<CheckSession>(() => CheckSession(getIt()));

    // ── Presentation ────────────────────────────────────────────────────
    // Registered as a factory per SI-04. Because this ViewModel also holds
    // app-lifetime session state, `main()` resolves it exactly once and
    // passes that instance into the widget tree — never call
    // `GetIt.instance<AuthProvider>()` anywhere else, or you will get a
    // second, disconnected session.
    getIt.registerFactory<AuthProvider>(
      () => AuthProvider(
        loginUser: getIt(),
        registerUser: getIt(),
        verifyOtp: getIt(),
        resendOtp: getIt(),
        logoutUser: getIt(),
        checkSession: getIt(),
      ),
    );
  }
}
