import 'package:flutter/material.dart';

/// Responsive layout helpers spanning small phones through iPad/tablets.
abstract final class Responsive {
  static const double tabletBreakpoint = 700;
  static const double desktopBreakpoint = 1050;

  static bool isSmallPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  /// Product grid column count adaptive to screen width.
  static int productColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1100) return 4;
    if (width >= 720) return 3;
    return 2;
  }

  /// Max centered content width for tablets/large screens.
  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1200) return 1140;
    return width;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final horizontal = isTablet(context) ? 24.0 : 14.0;
    return EdgeInsets.symmetric(horizontal: horizontal, vertical: 12);
  }
}
