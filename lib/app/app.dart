import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/config/responsive_config.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import 'router.dart';

/// Root widget.
///
/// Seeds the responsive scaling engine from `MaterialApp.builder` — the
/// lowest context that is guaranteed to have a [MediaQuery] above it, so
/// metrics recompute automatically on rotation and resize.
class WalletApp extends StatefulWidget {
  const WalletApp({super.key, required this.authProvider});

  final AuthProvider authProvider;

  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  /// Created exactly once.
  ///
  /// `GoRouter` owns the navigation stack, so rebuilding it would discard the
  /// current route. Holding it in state also keeps the `refreshListenable`
  /// subscription stable for the app's lifetime.
  late final GoRouter _router = createRouter(widget.authProvider);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: widget.authProvider,
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            title: 'Mobile Wallet',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.system,
            builder: (context, child) {
              ResponsiveConfig.init(context);
              return child ?? const SizedBox.shrink();
            },
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
