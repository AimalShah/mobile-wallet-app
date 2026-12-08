import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../core/services/logger/logger_service.dart';
import '../core/services/storage/secure_storage_service.dart';
import '../features/auth/auth_di.dart';
import '../features/wallet/wallet_di.dart';

/// Wires the whole object graph.
///
/// Registration runs in dependency order — core services first, then features
/// bottom-up (data source → repository → use case → ViewModel). Features never
/// reach into each other directly; they only share `core/`.
///
/// Call once from `main()` before `runApp`.
Future<void> initializeDependencies() async {
  final getIt = GetIt.instance;

  // ── Core services (lazy singletons — stateless and shared) ────────────
  getIt.registerLazySingleton<SecureStorageService>(
    SecureStorageService.new,
  );

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      storage: getIt(),
      logger: const LoggerService('ApiClient'),
    ),
  );

  // ── Features ──────────────────────────────────────────────────────────
  await const AuthDi().init();
  await const WalletDi().init();
}

/// Tears everything down — used by tests between cases.
Future<void> resetDependencies() => GetIt.instance.reset();
