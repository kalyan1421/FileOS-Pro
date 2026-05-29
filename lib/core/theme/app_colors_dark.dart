import 'package:flutter/material.dart';

/// FilmOS Pro — Design System v2, Dark theme.
///
/// For low-ambient-light use (server rooms, broadcast suites, late edits).
/// Cool charcoal base (blue-indigo shifted) — NOT warm brown. Electric Indigo
/// accent, brightened for dark surfaces. Money is Copper, not gold.
class AppColorsDark {
  AppColorsDark._();

  // ── Backgrounds — cool charcoal (blue-indigo shifted) ────────────────
  static const Color bg0 = Color(0xFF0D0E18); // page canvas
  static const Color bg1 = Color(0xFF11131F); // sidebar, topbar
  static const Color bg2 = Color(0xFF171A2C); // card, primary surface
  static const Color bg3 = Color(0xFF1D2137); // input fill, secondary raised
  static const Color bg4 = Color(0xFF252942); // hover state
  static const Color bg5 = Color(0xFF2D3250); // pressed state

  // ── Borders ───────────────────────────────────────────────────────────
  static const Color b1 = Color(0xFF2A2E50);
  static const Color b2 = Color(0xFF353960);
  static const Color b3 = Color(0xFF424870);

  // ── Text — warm-neutral whites against cool backgrounds ──────────────
  static const Color t1 = Color(0xFFF2F0E8);
  static const Color t2 = Color(0xFFC2BEB4);
  static const Color t3 = Color(0xFF817A72);
  static const Color t4 = Color(0xFF565049);

  // ── Primary Accent — Electric Indigo (brighter for dark bg) ──────────
  static const Color accent = Color(0xFF7B6EF9);
  static const Color accent2 = Color(0xFF9B92FA);
  static const Color accentDark = Color(0xFF5047C8);
  static const Color accentBg = Color(0xFF141130);
  static const Color accentOnLight = Color(0xFF5445DC); // on white/paper (AA)

  // ── Semantic ─────────────────────────────────────────────────────────
  static const Color green = Color(0xFF2BD47A);
  static const Color greenDim = Color(0xFF1A9E5A);
  static const Color greenBg = Color(0xFF0A1D12);

  static const Color amber = Color(0xFFF49040);
  static const Color amberDim = Color(0xFFC47028);
  static const Color amberBg = Color(0xFF1E0E03);

  static const Color red = Color(0xFFF25F5F);
  static const Color redDim = Color(0xFFBE3030);
  static const Color redBg = Color(0xFF1C0A0A);

  static const Color teal = Color(0xFF22D3EE);
  static const Color tealDim = Color(0xFF0E9DB0);
  static const Color tealBg = Color(0xFF0A1A1F);

  // ── Budget / Money — Copper ───────────────────────────────────────────
  static const Color copper = Color(0xFFD49040);
  static const Color copperDim = Color(0xFFA86E28);
  static const Color copperBg = Color(0xFF1E1506);

  // Legacy `gold*` aliases → copper.
  static const Color gold = copper;
  static const Color goldDim = copperDim;
  static const Color goldBg = copperBg;

  // ── Department palette ────────────────────────────────────────────────
  static const Color deptBlue = Color(0xFF5B8FFF);
  static const Color deptCyan = Color(0xFF22D3EE);
  static const Color deptAmber = Color(0xFFF5BC4E);
  static const Color deptOrange = Color(0xFFF47C3C);
  static const Color deptRed = Color(0xFFF16363);
  static const Color deptPink = Color(0xFFF472B6);
  static const Color deptPurple = Color(0xFF8B6DFF);
  static const Color deptGreen = Color(0xFF34D399);
  static const Color deptTeal = Color(0xFF14B8A6);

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
