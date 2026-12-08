import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/wallet_entity.dart';

/// Contract for wallet reads.
///
/// There is deliberately no `setBalance` — the only way money moves is via
/// the backend's transfer/deposit/withdrawal endpoints, which post balanced
/// ledger entries (SRS `FR-FIN-01`).
abstract class WalletRepository {
  /// Fetches the signed-in user's wallet, balance included.
  Future<Either<Failure, WalletEntity>> getWallet();

  /// Resolves a phone number or wallet reference to a recipient preview.
  ///
  /// Returns only the display name and a masked reference — never the full
  /// wallet identifier (SRS `FR-TRF-02`).
  Future<Either<Failure, WalletEntity>> lookupRecipient(String query);
}
