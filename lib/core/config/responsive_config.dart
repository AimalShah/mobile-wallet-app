import 'package:flutter/widgets.dart';

/// Proportional scaling engine.
///
/// Captures the device dimensions and scales values from a reference design
/// (iPhone 13/14 Pro for mobile, iPad Pro 11" for tablets) so that a value
/// written against the design compiles to the correct physical size on any
/// screen or orientation.
///
/// Reference: "Flutter Clean Architecture" — Moeen Ahmad.
/// Never hardcode raw pixel values in widgets; use the `ResponsiveNum`
/// extensions in `core/extensions/responsive_extension.dart` instead.
class ResponsiveConfig {
  ResponsiveConfig._();

  static const Size mobileReferenceSize = Size(375, 812);
  static const Size tabletReferenceSize = Size(834, 1194);

  /// Shortest side at (and above) which a device is treated as a tablet.
  static const double tabletShortestSideThreshold = 600;

  static late double screenWidth;
  static late double screenHeight;
  static late Orientation orientation;
  static late bool isTablet;

  static late double _mobileRefWidth;
  static late double _mobileRefHeight;
  static late double _tabletRefWidth;
  static late double _tabletRefHeight;

  static bool _initialized = false;

  /// Whether the scaling engine has been seeded with a [BuildContext].
  static bool get isInitialized => _initialized;

  /// Seeds the engine. Must be called before any scaling accessor is used.
  ///
  /// Typically invoked from a `LayoutBuilder` at the root of the app so that
  /// every metric recomputes automatically on rotation or resize.
  static void init(
    BuildContext context, {
    Size mobileSize = mobileReferenceSize,
    Size tabletSize = tabletReferenceSize,
    bool Function(Size size)? customTabletCheck,
  }) {
    final size = MediaQuery.sizeOf(context);

    screenWidth = size.width;
    screenHeight = size.height;
    orientation = MediaQuery.orientationOf(context);

    _mobileRefWidth = mobileSize.width;
    _mobileRefHeight = mobileSize.height;
    _tabletRefWidth = tabletSize.width;
    _tabletRefHeight = tabletSize.height;

    isTablet = customTabletCheck?.call(size) ?? _defaultTabletCheck(size);

    _initialized = true;
  }

  static bool _defaultTabletCheck(Size size) =>
      size.shortestSide >= tabletShortestSideThreshold &&
      (size.height / size.width) < 1.6;

  /// Scales a design height onto the current screen height.
  static double height(double inputHeight) {
    _assertInitialized();
    final refHeight = isTablet ? _tabletRefHeight : _mobileRefHeight;
    return (inputHeight / refHeight) * screenHeight;
  }

  /// Scales a design width onto the current screen width.
  static double width(double inputWidth) {
    _assertInitialized();
    final refWidth = isTablet ? _tabletRefWidth : _mobileRefWidth;
    return (inputWidth / refWidth) * screenWidth;
  }

  /// Scales a font size against the reference width.
  static double scale(double fontSize) {
    _assertInitialized();
    final refWidth = isTablet ? _tabletRefWidth : _mobileRefWidth;
    return (fontSize / refWidth) * screenWidth;
  }

  /// Scales a corner radius against the reference width.
  static double radius(double radius) {
    _assertInitialized();
    final refWidth = isTablet ? _tabletRefWidth : _mobileRefWidth;
    return (radius / refWidth) * screenWidth;
  }

  static void _assertInitialized() {
    if (!_initialized) {
      throw StateError(
        'ResponsiveConfig has not been initialized. Wrap the app root in a '
        'LayoutBuilder that calls ResponsiveConfig.init(context) — see '
        'lib/app/app.dart.',
      );
    }
  }
}
