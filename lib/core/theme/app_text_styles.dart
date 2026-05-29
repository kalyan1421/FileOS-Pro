import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Numbers should hold their column in dense tables — fixed-width digits.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle get _base => GoogleFonts.plusJakartaSans(
        color: AppColors.t1,
        height: 1.4,
      );

  // ── Editorial display serif — DM Serif Display ──────────────────
  // Used for hero numbers and section headers that should feel like a
  // film magazine. Pair with Plus Jakarta Sans for everything else.
  static TextStyle get displaySerif => GoogleFonts.dmSerifDisplay(
        color: AppColors.t1,
        fontSize: 36,
        height: 1.0,
        letterSpacing: -0.5,
      );

  /// Hero number (₹2.4Cr, "Day 12", "94", etc.) — bigger + heavier serif.
  static TextStyle get numericLarge => GoogleFonts.dmSerifDisplay(
        color: AppColors.t1,
        fontSize: 56,
        height: 0.95,
        letterSpacing: -1.5,
      );

  /// Section heading on mobile — editorial serif at human size.
  static TextStyle get editorial => GoogleFonts.dmSerifDisplay(
        color: AppColors.t1,
        fontSize: 22,
        height: 1.15,
        letterSpacing: -0.2,
      );

  /// Italic eyebrow used like a film-magazine kicker above a section.
  static TextStyle get kicker => GoogleFonts.dmSerifDisplay(
        color: AppColors.gold,
        fontSize: 12,
        fontStyle: FontStyle.italic,
        height: 1.0,
        letterSpacing: 0.3,
      );

  // Display
  static TextStyle get display => _base.copyWith(
      fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.1);

  static TextStyle get h1 => _base.copyWith(
      fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.2);

  static TextStyle get h2 =>
      _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3);

  static TextStyle get h3 =>
      _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.2);

  // Body
  static TextStyle get bodyLg =>
      _base.copyWith(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);

  static TextStyle get body =>
      _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400, height: 1.5);

  static TextStyle get bodySm =>
      _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5);

  // Labels
  static TextStyle get labelLg =>
      _base.copyWith(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0);

  static TextStyle get label =>
      _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0);

  static TextStyle get labelSm => _base.copyWith(
      fontSize: 10,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.t3);

  static TextStyle get labelXs => _base.copyWith(
      fontSize: 9,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
      color: AppColors.t3);

  // Numbers / Metrics
  static TextStyle get metric => GoogleFonts.plusJakartaSans(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
      color: AppColors.t1,
      height: 1.0,
      fontFeatures: _tabular);

  static TextStyle get metricMd => GoogleFonts.plusJakartaSans(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.t1,
      height: 1.0,
      fontFeatures: _tabular);

  static TextStyle get metricSm => GoogleFonts.plusJakartaSans(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: AppColors.t1,
      fontFeatures: _tabular);

  // Code / Mono (dept codes, PO numbers)
  static TextStyle get code => GoogleFonts.jetBrainsMono(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.accent2,
      letterSpacing: 0.5);

  static TextStyle muted(TextStyle base) => base.copyWith(color: AppColors.t2);
  static TextStyle hint(TextStyle base) => base.copyWith(color: AppColors.t3);
  static TextStyle colored(TextStyle base, Color c) => base.copyWith(color: c);
}
