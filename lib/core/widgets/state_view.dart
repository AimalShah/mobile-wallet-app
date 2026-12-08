import 'package:flutter/material.dart';

import '../extensions/responsive_extension.dart';
import '../theme/app_colors.dart';

/// The three states every async screen must design for explicitly
/// (SRS `UI-05`): loading, error, and empty — plus the data case.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.isLoading,
    this.error,
    this.isEmpty = false,
    this.onRetry,
    this.loadingLabel = 'Loading…',
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptySubtitle,
    this.child,
  });

  final bool isLoading;

  /// Non-null renders the error state.
  final Object? error;

  /// True renders the empty state (only consulted when not loading/error).
  final bool isEmpty;
  final VoidCallback? onRetry;
  final String loadingLabel;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptySubtitle;

  /// The data widget, rendered when loading is false and there is no error.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return _Loading(label: loadingLabel);

    if (error != null) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        iconColor: AppColors.danger,
        title: 'Something went wrong',
        subtitle: error.toString(),
        actionLabel: onRetry == null ? null : 'Try again',
        onAction: onRetry,
      );
    }

    if (isEmpty) {
      return _Message(
        icon: emptyIcon,
        iconColor: AppColors.textMuted,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: onRetry == null ? null : 'Refresh',
        onAction: onRetry,
      );
    }

    return child ?? const SizedBox.shrink();
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          12.ht,
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.sp, color: iconColor),
            12.ht,
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              6.ht,
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (actionLabel != null) ...[
              16.ht,
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(140, 44),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
