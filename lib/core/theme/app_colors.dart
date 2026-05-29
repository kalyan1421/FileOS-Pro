import 'package:flutter/material.dart';

import 'app_colors_dark.dart';
import 'app_colors_light.dart';

/// Theme-aware color API (Design System v2).
///
/// Screens reference `AppColors.accent`, `AppColors.bg0`, etc. exactly as
/// before — but values now resolve at runtime against the active theme.
/// Because these are getters (not `const`), they cannot be used inside `const`
/// expressions.
///
/// [setTheme] is called from the app root whenever the active [ThemeMode]
/// resolves, before the matching [ThemeData] is built.
class AppColors {
  AppColors._();

  static bool _isDark = false; // light is primary (Design System v2)

  static void setTheme(Brightness b) => _isDark = b == Brightness.dark;
  static bool get isDark => _isDark;

  // ── Backgrounds ───────────────────────────────────────────────────────
  static Color get bg0 => _isDark ? AppColorsDark.bg0 : AppColorsLight.bg0;
  static Color get bg1 => _isDark ? AppColorsDark.bg1 : AppColorsLight.bg1;
  static Color get bg2 => _isDark ? AppColorsDark.bg2 : AppColorsLight.bg2;
  static Color get bg3 => _isDark ? AppColorsDark.bg3 : AppColorsLight.bg3;
  static Color get bg4 => _isDark ? AppColorsDark.bg4 : AppColorsLight.bg4;
  static Color get bg5 => _isDark ? AppColorsDark.bg5 : AppColorsLight.bg5;

  // ── Borders ───────────────────────────────────────────────────────────
  static Color get b1 => _isDark ? AppColorsDark.b1 : AppColorsLight.b1;
  static Color get b2 => _isDark ? AppColorsDark.b2 : AppColorsLight.b2;
  static Color get b3 => _isDark ? AppColorsDark.b3 : AppColorsLight.b3;

  // ── Text ──────────────────────────────────────────────────────────────
  static Color get t1 => _isDark ? AppColorsDark.t1 : AppColorsLight.t1;
  static Color get t2 => _isDark ? AppColorsDark.t2 : AppColorsLight.t2;
  static Color get t3 => _isDark ? AppColorsDark.t3 : AppColorsLight.t3;
  static Color get t4 => _isDark ? AppColorsDark.t4 : AppColorsLight.t4;

  // ── Accent ────────────────────────────────────────────────────────────
  static Color get accent => _isDark ? AppColorsDark.accent : AppColorsLight.accent;
  static Color get accent2 => _isDark ? AppColorsDark.accent2 : AppColorsLight.accent2;
  static Color get accentDark =>
      _isDark ? AppColorsDark.accentDark : AppColorsLight.accentDark;
  static Color get accentBg => _isDark ? AppColorsDark.accentBg : AppColorsLight.accentBg;
  static Color get accentOnLight =>
      _isDark ? AppColorsDark.accentOnLight : AppColorsLight.accentOnLight;

  // ── Green ─────────────────────────────────────────────────────────────
  static Color get green => _isDark ? AppColorsDark.green : AppColorsLight.green;
  static Color get greenDim => _isDark ? AppColorsDark.greenDim : AppColorsLight.greenDim;
  static Color get greenBg => _isDark ? AppColorsDark.greenBg : AppColorsLight.greenBg;

  // ── Amber ─────────────────────────────────────────────────────────────
  static Color get amber => _isDark ? AppColorsDark.amber : AppColorsLight.amber;
  static Color get amberDim => _isDark ? AppColorsDark.amberDim : AppColorsLight.amberDim;
  static Color get amberBg => _isDark ? AppColorsDark.amberBg : AppColorsLight.amberBg;

  // ── Red ───────────────────────────────────────────────────────────────
  static Color get red => _isDark ? AppColorsDark.red : AppColorsLight.red;
  static Color get redDim => _isDark ? AppColorsDark.redDim : AppColorsLight.redDim;
  static Color get redBg => _isDark ? AppColorsDark.redBg : AppColorsLight.redBg;

  // ── Teal ──────────────────────────────────────────────────────────────
  static Color get teal => _isDark ? AppColorsDark.teal : AppColorsLight.teal;
  static Color get tealDim => _isDark ? AppColorsDark.tealDim : AppColorsLight.tealDim;
  static Color get tealBg => _isDark ? AppColorsDark.tealBg : AppColorsLight.tealBg;

  // ── Budget / Money — Copper (+ legacy gold aliases) ──────────────────
  static Color get copper => _isDark ? AppColorsDark.copper : AppColorsLight.copper;
  static Color get copperDim =>
      _isDark ? AppColorsDark.copperDim : AppColorsLight.copperDim;
  static Color get copperBg => _isDark ? AppColorsDark.copperBg : AppColorsLight.copperBg;
  static Color get gold => _isDark ? AppColorsDark.gold : AppColorsLight.gold;
  static Color get goldDim => _isDark ? AppColorsDark.goldDim : AppColorsLight.goldDim;
  static Color get goldBg => _isDark ? AppColorsDark.goldBg : AppColorsLight.goldBg;

  // ── Department palette ────────────────────────────────────────────────
  static Color get deptBlue => _isDark ? AppColorsDark.deptBlue : AppColorsLight.deptBlue;
  static Color get deptCyan => _isDark ? AppColorsDark.deptCyan : AppColorsLight.deptCyan;
  static Color get deptAmber =>
      _isDark ? AppColorsDark.deptAmber : AppColorsLight.deptAmber;
  static Color get deptOrange =>
      _isDark ? AppColorsDark.deptOrange : AppColorsLight.deptOrange;
  static Color get deptRed => _isDark ? AppColorsDark.deptRed : AppColorsLight.deptRed;
  static Color get deptPink => _isDark ? AppColorsDark.deptPink : AppColorsLight.deptPink;
  static Color get deptPurple =>
      _isDark ? AppColorsDark.deptPurple : AppColorsLight.deptPurple;
  static Color get deptGreen =>
      _isDark ? AppColorsDark.deptGreen : AppColorsLight.deptGreen;
  static Color get deptTeal => _isDark ? AppColorsDark.deptTeal : AppColorsLight.deptTeal;

  // ── Status helpers ────────────────────────────────────────────────────
  static Color statusColor(String s) =>
      _isDark ? AppColorsDark.statusColor(s) : AppColorsLight.statusColor(s);
  static Color statusBg(String s) =>
      _isDark ? AppColorsDark.statusBg(s) : AppColorsLight.statusBg(s);
}
