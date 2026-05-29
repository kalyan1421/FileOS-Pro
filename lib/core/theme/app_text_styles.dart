import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// FilmOS Pro — Design System v2 typography.
///
/// Inter for UI/body (precision tooling, tight tabular numerals), Space Grotesk
/// for display/metrics (geometric, technical — reads as instrument, not film
/// magazine), JetBrains Mono for codes/IDs/amounts. The former DM Serif styles
/// (`editorial`, `kicker`, `numericLarge`, `displaySerif`) are retained by name
/// but re-pointed to Space Grotesk so the serif is retired without breaking
/// call sites.
class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle get _inter => GoogleFonts.inter(
        color: AppColors.t1,
        height: 1.45,
      );

  static TextStyle get _spaceGrotesk => GoogleFonts.spaceGrotesk(
        color: AppColors.t1,
        height: 1.1,
      );

  // ── Display / Headings (Space Grotesk) ──────────────────────────────
  static TextStyle get display => _spaceGrotesk.copyWith(
      fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.1);

  static TextStyle get h1 => _spaceGrotesk.copyWith(
      fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.2);

  static TextStyle get h2 => _spaceGrotesk.copyWith(
      fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.3);

  static TextStyle get h3 => _spaceGrotesk.copyWith(
      fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.2);

  // ── Retired serif names → Space Grotesk (kept for call-site compat) ──
  static TextStyle get displaySerif => _spaceGrotesk.copyWith(
      fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.05);

  /// Hero number ("Day 12", "94", etc.) — large Space Grotesk, tabular.
  static TextStyle get numericLarge => _spaceGrotesk.copyWith(
      fontSize: 52,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.5,
      height: 0.95,
      fontFeatures: _tabular);

  /// Mobile section heading — Space Grotesk at human size.
  static TextStyle get editorial => _spaceGrotesk.copyWith(
      fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.15);

  /// Eyebrow kicker above a section — small all-caps, muted accent.
  static TextStyle get kicker => _inter.copyWith(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.12,
      height: 1.0,
      color: AppColors.accent);

  // ── Large numbers / Metrics (Space Grotesk, tabular) ────────────────
  static TextStyle get metric => _spaceGrotesk.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.0,
      fontFeatures: _tabular);

  static TextStyle get metricMd => _spaceGrotesk.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.0,
      fontFeatures: _tabular);

  static TextStyle get metricSm => _spaceGrotesk.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: 1.0,
      fontFeatures: _tabular);

  // ── Body (Inter) ─────────────────────────────────────────────────────
  static TextStyle get bodyLg =>
      _inter.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6);

  static TextStyle get body =>
      _inter.copyWith(fontSize: 13, fontWeight: FontWeight.w400, height: 1.5);

  static TextStyle get bodySm =>
      _inter.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5);

  // ── Labels (Inter, tight) ─────────────────────────────────────────────
  static TextStyle get labelLg =>
      _inter.copyWith(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0);

  static TextStyle get label =>
      _inter.copyWith(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0);

  /// All-caps section divider header (e.g. "BUDGET", "AWAITING YOU").
  static TextStyle get sectionCaps => _inter.copyWith(
      fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.08, color: AppColors.t3);

  static TextStyle get labelSm => _inter.copyWith(
      fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.06, color: AppColors.t3);

  static TextStyle get labelXs => _inter.copyWith(
      fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.08, color: AppColors.t3);

  // ── Code / Mono (JetBrains Mono) ──────────────────────────────────────
  static TextStyle get code => GoogleFonts.jetBrainsMono(
      fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.accent2, letterSpacing: 0.03);

  static TextStyle get codeSm => GoogleFonts.jetBrainsMono(
      fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.t2, letterSpacing: 0.02);

  // ── Modifiers ──────────────────────────────────────────────────────────
  static TextStyle muted(TextStyle base) => base.copyWith(color: AppColors.t2);
  static TextStyle hint(TextStyle base) => base.copyWith(color: AppColors.t3);
  static TextStyle colored(TextStyle base, Color c) => base.copyWith(color: c);
}
