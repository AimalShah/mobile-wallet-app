import 'package:flutter/widgets.dart';

import '../config/responsive_config.dart';

/// Ergonomic scaling shortcuts.
///
/// Instead of `MediaQuery.of(context).size.width * (16 / 375)` write `16.w`.
/// Instead of a calculated `SizedBox(height: ...)` write `16.ht`.
///
/// Widgets must never contain raw pixel literals; these extensions are the
/// only sanctioned way to size and space UI (SRS `SI-08`).
extension ResponsiveNum on num {
  /// Scaled height from the design reference.
  double get h => ResponsiveConfig.height(toDouble());

  /// Scaled width from the design reference.
  double get w => ResponsiveConfig.width(toDouble());

  /// Scaled font size from the design reference.
  double get sp => ResponsiveConfig.scale(toDouble());

  /// Scaled corner radius from the design reference.
  double get r => ResponsiveConfig.radius(toDouble());

  /// Responsive vertical spacer.
  SizedBox get ht => SizedBox(height: ResponsiveConfig.height(toDouble()));

  /// Responsive horizontal spacer.
  SizedBox get wt => SizedBox(width: ResponsiveConfig.width(toDouble()));
}

/// Device-level accessors for the current build context.
extension ScreenSize on BuildContext {
  double get screenHeight => MediaQuery.sizeOf(this).height;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isTablet => ResponsiveConfig.isTablet;
  Orientation get screenOrientation => ResponsiveConfig.orientation;
  double get pixelRatio => MediaQuery.devicePixelRatioOf(this);
  EdgeInsets get safeArea => MediaQuery.paddingOf(this);
  bool get isLandscape => screenOrientation == Orientation.landscape;
}
