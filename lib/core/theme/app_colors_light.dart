import 'package:flutter/material.dart';

/// FilmOS Pro — Design System v2, Light theme (primary).
///
/// Cool-indigo-shifted whites with Electric Indigo (#5445DC) as the committed
/// accent. NOT warm cream, NOT neutral gray — the cool tint is the
/// differentiator from generic SaaS. Money is Copper, not gold.
class AppColorsLight {
  AppColorsLight._();

  // ── Backgrounds — subtle cool-indigo tint on every surface ───────────
  static const Color bg0 = Color(0xFFF8F7FF); // page canvas
  static const Color bg1 = Color(0xFFF1F0FA); // sidebar, topbar, rail
  static const Color bg2 = Color(0xFFFFFFFF); // card, primary content surface
  static const Color bg3 = Color(0xFFF3F2FB); // input fill, secondary raised
  static const Color bg4 = Color(0xFFECEAF7); // hover state, selected row bg
  static const Color bg5 = Color(0xFFE5E3F5); // pressed state

  // ── Borders ──────────────────────────────────────────────────────────
  static const Color b1 = Color(0xFFE3E1F2); // default border (0.5–1px)
  static const Color b2 = Color(0xFFD5D2EC); // emphasis border
  static const Color b3 = Color(0xFFC3C0E4); // strong border, focus ring base

  // ── Text — cool near-black ───────────────────────────────────────────
  static const Color t1 = Color(0xFF18182E); // primary
  static const Color t2 = Color(0xFF47466A); // secondary
  static const Color t3 = Color(0xFF73729E); // muted (labels, metadata)
  static const Color t4 = Color(0xFF9B9BB8); // hint, placeholder

  // ── Primary Accent — Electric Indigo (WCAG AA on white) ──────────────
  static const Color accent = Color(0xFF5445DC); // primary action, links, active
  static const Color accent2 = Color(0xFF7060F0); // hover, lighter uses
  static const Color accentDark = Color(0xFF3D30B8); // pressed state
  static const Color accentBg = Color(0xFFEEEAFF); // tint fill for accent surfaces
  static const Color accentOnLight = Color(0xFF5445DC); // on white/paper (AA)

  // ── Semantic — Green (success, approved, on track) ───────────────────
  static const Color green = Color(0xFF1A7A4A);
  static const Color greenDim = Color(0xFF116035);
  static const Color greenBg = Color(0xFFEEF9F3);

  // ── Semantic — Amber (warning, monitor) — orange-shifted ─────────────
  static const Color amber = Color(0xFFB86818);
  static const Color amberDim = Color(0xFF8A4D10);
  static const Color amberBg = Color(0xFFFEF4E8);

  // ── Semantic — Red (critical, rejected, danger) ──────────────────────
  static const Color red = Color(0xFFC02828);
  static const Color redDim = Color(0xFF941818);
  static const Color redBg = Color(0xFFFEF0F0);

  // ── Semantic — Teal (info, neutral status) ───────────────────────────
  static const Color teal = Color(0xFF0D8EAA);
  static const Color tealDim = Color(0xFF0A6E84);
  static const Color tealBg = Color(0xFFEAF7FA);

  // ── Budget / Money — Copper (NOT gold; industrial craft, not awards) ─
  static const Color copper = Color(0xFF976018);
  static const Color copperDim = Color(0xFF714810);
  static const Color copperBg = Color(0xFFFEF4E8);

  // Legacy `gold*` aliases → copper, so existing money refs read copper
  // without touching call sites.
  static const Color gold = copper;
  static const Color goldDim = copperDim;
  static const Color goldBg = copperBg;

  // ── Department palette ────────────────────────────────────────────────
  static const Color deptBlue = Color(0xFF1A63C8);
  static const Color deptCyan = Color(0xFF0D8EAA);
  static const Color deptAmber = Color(0xFFB86818);
  static const Color deptOrange = Color(0xFFBF4A18);
  static const Color deptRed = Color(0xFFC02828);
  static const Color deptPink = Color(0xFFAA2060);
  static const Color deptPurple = Color(0xFF6040C0);
  static const Color deptGreen = Color(0xFF1A7A4A);
  static const Color deptTeal = Color(0xFF0D8EAA);

  // ── Status helpers ────────────────────────────────────────────────────
  static Color statusColor(String status) => switch (status) {
        'critical' || 'error' => red,
        'monitor' || 'warning' => amber,
        'on_track' || 'success' => green,
        'info' => teal,
        _ => t3,
      };

  static Color statusBg(String status) => switch (status) {
        'critical' || 'error' => redBg,
        'monitor' || 'warning' => amberBg,
        'on_track' || 'success' => greenBg,
        'info' => tealBg,
        _ => bg3,
      };
}
