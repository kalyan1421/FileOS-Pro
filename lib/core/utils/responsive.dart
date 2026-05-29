import 'package:flutter/widgets.dart';

class Responsive {
  Responsive._();

  static bool isMobile(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width < 768;

  static bool isTablet(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 768 &&
      MediaQuery.of(ctx).size.width < 1200;

  static bool isDesktop(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 1200;

  static T value<T>(
    BuildContext ctx, {
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    if (isMobile(ctx)) return mobile;
    if (isTablet(ctx)) return tablet ?? desktop;
    return desktop;
  }
}
