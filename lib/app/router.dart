import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/verify_otp_screen.dart';
import '../features/wallet/presentation/screens/home_screen.dart';
import 'routes.dart';

/// Application router.
///
/// Session-aware: [authProvider] is the `refreshListenable`, so signing in or
/// out re-evaluates the redirect guard and moves the user automatically
/// (SRS §3.1.2).
GoRouter createRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: Routes.login,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;

      // Session still being restored — don't bounce the user anywhere yet.
      if (authProvider.status == AuthStatus.initial ||
          authProvider.status == AuthStatus.loading) {
        return null;
      }

      final signedIn = authProvider.isAuthenticated;
      final onPublicRoute = Routes.isPublic(location);

      if (!signedIn && !onPublicRoute) return Routes.login;
      if (signedIn && onPublicRoute && location != Routes.splash) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.verifyOtp,
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Reset password',
          subtitle: 'Password reset will request a time-limited token from '
              'the backend (FR-AUTH-06).',
        ),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: Routes.transactions,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Transactions',
          subtitle: 'History, filtering and receipts ship in Phase 5 '
              '(FR-TXN-01…08).',
        ),
      ),
      GoRoute(
        path: Routes.sendMoney,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Send money',
          subtitle: 'The nine-step transfer flow ships in Phase 5 '
              '(FR-TRF-01…11).',
        ),
      ),
      GoRoute(
        path: Routes.addMoney,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Add money',
          subtitle: 'Simulated deposits against the Mock Bank (FR-DEP-01…06).',
        ),
      ),
      GoRoute(
        path: Routes.withdraw,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Withdraw',
          subtitle: 'Simulated withdrawals with rollback on rejection '
              '(FR-WDR-01…04).',
        ),
      ),
      GoRoute(
        path: Routes.cards,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Virtual cards',
          subtitle: 'Issue, freeze and limit simulated cards (FR-CRD-01…07).',
        ),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Profile',
          subtitle: 'Account settings, transaction PIN and sign out.',
        ),
      ),
    ],
    errorBuilder: (context, state) => _PlaceholderScreen(
      title: 'Page not found',
      subtitle: 'No route matches ${state.uri}.',
    ),
  );
}

/// Honest placeholder for slices that are specified but not yet implemented.
///
/// Rather than rendering a blank screen, it states which requirement the
/// screen will satisfy — so a reviewer can tell scaffolding from omission.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_outlined,
                size: 40,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
