import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/routes.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/simulated_banner.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/wallet_entity.dart';
import '../providers/wallet_provider.dart';

/// Wallet dashboard — the app's landing screen once signed in.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Factory registration gives a fresh ViewModel per visit; `provider`
    // disposes it when this route is popped.
    return ChangeNotifierProvider<WalletProvider>(
      create: (_) => GetIt.instance<WalletProvider>()..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    final auth = context.watch<AuthProvider>();

    final name = auth.user?.fullName.split(' ').first ?? 'there';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SimulatedBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: walletProvider.load,
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  children: [
                    _Header(name: name),
                    16.ht,
                    StateView(
                      isLoading: walletProvider.isLoading,
                      error: walletProvider.errorMessage,
                      onRetry: walletProvider.load,
                      child: walletProvider.wallet == null
                          ? const SizedBox.shrink()
                          : _BalanceCard(wallet: walletProvider.wallet!),
                    ),
                    20.ht,
                    if (walletProvider.hasData) ...[
                      _QuickActions(wallet: walletProvider.wallet!),
                      24.ht,
                      _RecentSection(),
                    ],
                    24.ht,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                name,
                style: theme.textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColors.primaryLight,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.primaryDark,
            ),
          ),
        ),
        8.wt,
        IconButton(
          tooltip: 'Sign out',
          onPressed: () async {
            await auth.signOut();
            if (context.mounted) context.go(Routes.login);
          },
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});

  final WalletEntity wallet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Available balance',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  wallet.status.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          6.ht,
          Text(
            Money.format(wallet.availableBalancePaisa),
            style: theme.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          16.ht,
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 14.sp, color: Colors.white.withValues(alpha: 0.85)),
              6.wt,
              Text(
                wallet.reference,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const Spacer(),
              Text(
                wallet.currency,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.wallet});

  final WalletEntity wallet;

  @override
  Widget build(BuildContext context) {
    final blocked = wallet.blockedReason;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Action(
          icon: Icons.arrow_upward_rounded,
          label: 'Send',
          color: AppColors.primary,
          onTap: blocked == null
              ? () => context.go(Routes.sendMoney)
              : () => _showBlocked(context, blocked),
        ),
        _Action(
          icon: Icons.add_rounded,
          label: 'Add money',
          color: AppColors.info,
          onTap: () => context.go(Routes.addMoney),
        ),
        _Action(
          icon: Icons.arrow_downward_rounded,
          label: 'Withdraw',
          color: AppColors.warning,
          onTap: () => context.go(Routes.withdraw),
        ),
        _Action(
          icon: Icons.qr_code_scanner_rounded,
          label: 'Scan',
          color: AppColors.accent,
          onTap: () => context.go(Routes.sendMoney),
        ),
      ],
    );
  }

  void _showBlocked(BuildContext context, String reason) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(reason)),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
          child: Column(
            children: [
              Container(
                height: 46.r,
                width: 46.r,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22.sp),
              ),
              6.ht,
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Recent activity',
                  style: theme.textTheme.titleMedium),
            ),
            TextButton(
              onPressed: () => context.go(Routes.transactions),
              child: const Text('See all'),
            ),
          ],
        ),
        4.ht,
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 32.sp, color: AppColors.textMuted),
              10.ht,
              Text('No transactions yet',
                  style: theme.textTheme.titleSmall),
              4.ht,
              Text(
                'Add money to your wallet to see activity here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return NavigationBar(
      selectedIndex: location == Routes.transactions
          ? 1
          : location == Routes.cards
              ? 2
              : location == Routes.profile
                  ? 3
                  : 0,
      onDestinationSelected: (i) => switch (i) {
        1 => context.go(Routes.transactions),
        2 => context.go(Routes.cards),
        3 => context.go(Routes.profile),
        _ => context.go(Routes.home),
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'Activity',
        ),
        NavigationDestination(
          icon: Icon(Icons.credit_card_outlined),
          selectedIcon: Icon(Icons.credit_card_rounded),
          label: 'Cards',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
