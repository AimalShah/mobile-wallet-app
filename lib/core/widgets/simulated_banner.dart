import 'package:flutter/material.dart';

import '../extensions/responsive_extension.dart';
import '../theme/app_colors.dart';

/// Persistent "this is not real money" disclosure.
///
/// Required by `FR-DSCL-01` / `FR-DSCL-02`: visible on the dashboard and on
/// every receipt, non-dismissible.
class SimulatedBanner extends StatelessWidget {
  const SimulatedBanner({super.key, this.compact = false});

  /// Renders a slimmer variant for dense surfaces (receipts, sheets).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: compact ? 6.h : 8.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        border: const Border(
          bottom: BorderSide(color: AppColors.warning, width: 0.6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.science_outlined, size: 14.sp, color: AppColors.warning),
          6.wt,
          Flexible(
            child: Text(
              'Simulated environment — fake PKR, no real money moves',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
