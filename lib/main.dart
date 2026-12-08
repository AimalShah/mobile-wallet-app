import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app/app.dart';
import 'app/injection_container.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDependencies();

  // Resolve the single, app-lifetime session ViewModel before the first
  // frame so the router's redirect guard never sees an undecided state.
  final authProvider = GetIt.instance<AuthProvider>();
  await authProvider.restoreSession();

  runApp(WalletApp(authProvider: authProvider));
}
