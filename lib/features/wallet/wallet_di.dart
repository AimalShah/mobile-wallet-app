import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/wallet_remote_datasource.dart';
import 'data/repositories/wallet_repository_impl.dart';
import 'domain/repositories/wallet_repository.dart';
import 'domain/usecases/get_wallet.dart';
import 'domain/usecases/lookup_recipient.dart';
import 'presentation/providers/wallet_provider.dart';

/// Dependency registration for the wallet feature.
///
/// Mirrors `AuthDi`: data → domain contract → use cases → presentation.
class WalletDi {
  const WalletDi();

  Future<void> init() async {
    final getIt = GetIt.instance;

    // ── Data ────────────────────────────────────────────────────────────
    getIt.registerLazySingleton<WalletRemoteDataSource>(
      () => WalletRemoteDataSource(client: getIt<ApiClient>()),
    );

    // ── Domain ──────────────────────────────────────────────────────────
    getIt.registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(remoteDataSource: getIt()),
    );

    // ── Use cases ───────────────────────────────────────────────────────
    getIt.registerLazySingleton<GetWallet>(() => GetWallet(getIt()));
    getIt.registerLazySingleton<LookupRecipient>(
      () => LookupRecipient(getIt()),
    );

    // ── Presentation ────────────────────────────────────────────────────
    getIt.registerFactory<WalletProvider>(
      () => WalletProvider(getWallet: getIt()),
    );
  }
}
