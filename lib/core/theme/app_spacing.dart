import 'package:flutter/widgets.dart';

class AppSpacing {
  AppSpacing._();

  // Base 4px grid
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;

  // Page padding
  static const EdgeInsets pagePadding = EdgeInsets.all(24);
  static const EdgeInsets pagePaddingMobile = EdgeInsets.all(16);

  // Card padding
  static const EdgeInsets cardPadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 14);
  static const EdgeInsets cardPaddingCompact =
      EdgeInsets.symmetric(horizontal: 14, vertical: 10);

  // List item
  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 11);

  // Sidebar / shell
  static const double sidebarExpanded = 264.0;
  static const double sidebarCollapsed = 60.0;
  static const double topBarHeight = 56.0;
  static const double bottomNavHeight = 60.0;
}
