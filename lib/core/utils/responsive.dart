import 'package:flutter/widgets.dart';

/// Responsive screen size categories for adaptive IDE layouts.
enum DeviceLayout { mobile, tablet, desktop }

/// Breakpoint helpers for Mobile (<600), Tablet (600-1024), and Desktop (>=1024).
class Responsive {
  Responsive._();

  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;

  static DeviceLayout of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < mobileMaxWidth) return DeviceLayout.mobile;
    if (width < tabletMaxWidth) return DeviceLayout.tablet;
    return DeviceLayout.desktop;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == DeviceLayout.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == DeviceLayout.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == DeviceLayout.desktop;
}
