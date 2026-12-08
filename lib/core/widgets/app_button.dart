import 'package:flutter/material.dart';

import '../extensions/responsive_extension.dart';

/// Primary / secondary / danger button with built-in busy state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AppButtonVariant variant;
  final IconData? icon;

  /// When true the button fills the available width (default).
  final bool expand;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final child = loading
        ? SizedBox(
            height: 20.sp,
            width: 20.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: variant == AppButtonVariant.primary
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18.sp),
                8.wt,
              ],
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          );

    final onPressed = _enabled ? this.onPressed : null;

    return SizedBox(
      width: expand ? double.infinity : null,
      child: switch (variant) {
        AppButtonVariant.primary => ElevatedButton(
            onPressed: onPressed,
            child: child,
          ),
        AppButtonVariant.secondary => OutlinedButton(
            onPressed: onPressed,
            child: child,
          ),
        AppButtonVariant.text => TextButton(
            onPressed: onPressed,
            child: child,
          ),
      },
    );
  }
}

enum AppButtonVariant { primary, secondary, text }
