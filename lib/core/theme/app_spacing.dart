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

  // Section block padding (FSectionBlock internal — Sprint 3)
  static const EdgeInsets sectionPadding = EdgeInsets.fromLTRB(18, 14, 18, 14);

  // Data row padding (FDataRow internal — Sprint 3)
  static const EdgeInsets rowPadding =
      EdgeInsets.symmetric(horizontal: 16, vertical: 9);
  static const EdgeInsets rowPaddingCompact =
      EdgeInsets.symmetric(horizontal: 14, vertical: 7);

  // Card padding (retained — still referenced; retired in Sprint 3)
  static const EdgeInsets cardPadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 14);
  static const EdgeInsets cardPaddingCompact =
      EdgeInsets.symmetric(horizontal: 14, vertical: 10);

  // List item (retained — still referenced)
  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 11);

  // Shell dimensions.
  // NOTE: target v2 values are 52 / 200 with the hover-expand sidebar +
  // 40px status rail — those land in Sprint 2 with the shell rebuild. Current
  // values are kept so the existing shell does not shift before that pass.
  static const double sidebarExpanded = 264.0;
  static const double sidebarCollapsed = 60.0;
  static const double topBarHeight = 56.0;
  static const double statusRailHeight = 40.0; // Sprint 2 (FStatusRail)
  static const double bottomNavHeight = 60.0;
}
