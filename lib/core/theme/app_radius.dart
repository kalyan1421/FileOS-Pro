import 'package:flutter/widgets.dart';

class AppRadius {
  AppRadius._();

  // Design System v2 — tighter, more instrument-like scale.
  static const double xs = 3.0;
  static const double sm = 5.0;
  static const double md = 7.0;
  static const double lg = 10.0;
  static const double xl = 14.0;
  static const double xxl = 18.0;
  static const double pill = 100.0;

  static const BorderRadius xs_ = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius sm_ = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius md_ = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lg_ = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xl_ = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxl_ = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius pill_ = BorderRadius.all(Radius.circular(pill));
}
