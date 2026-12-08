import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/usecases/get_wallet.dart';

enum WalletStatus { initial, loading, loaded, error }

/// ViewModel for the wallet dashboard.
///
/// Registered as a **factory** so each visit to the dashboard gets a fresh
/// instance that `provider` disposes on navigation (SRS `SI-04`).
class WalletProvider extends ChangeNotifier {
  WalletProvider({required this.getWallet});

  final GetWallet getWallet;

  WalletStatus _status = WalletStatus.initial;
  WalletStatus get status => _status;

  WalletEntity? _wallet;
  WalletEntity? get wallet => _wallet;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == WalletStatus.loading;
  bool get hasData => _status == WalletStatus.loaded && _wallet != null;

  /// Loads (or reloads) the wallet. Safe to call repeatedly — pull to
  /// refresh simply re-invokes it.
  Future<void> load() async {
    _status = WalletStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final Either<Failure, WalletEntity> result =
        await getWallet(const NoParams());

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _status = WalletStatus.error;
      },
      (wallet) {
        _wallet = wallet;
        _status = WalletStatus.loaded;
      },
    );
    notifyListeners();
  }

  /// Clears a surfaced error so the UI stops showing it.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    if (_wallet != null) {
      _status = WalletStatus.loaded;
    }
    notifyListeners();
  }
}
