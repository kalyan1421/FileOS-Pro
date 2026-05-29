import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background Layers (dark theme) — warm-undertone blacks
  static const Color bg0 = Color(0xFF0C0A08);
  static const Color bg1 = Color(0xFF131110);
  static const Color bg2 = Color(0xFF1A1714);
  static const Color bg3 = Color(0xFF21201C);
  static const Color bg4 = Color(0xFF2A2825);
  static const Color bg5 = Color(0xFF33302C);

  // Borders — warm-neutral
  static const Color b1 = Color(0xFF2A2520);
  static const Color b2 = Color(0xFF352F28);
  static const Color b3 = Color(0xFF463F36);

  // Text — warm-neutral whites
  static const Color t1 = Color(0xFFF2EFE8);
  static const Color t2 = Color(0xFFBDB8AE);
  static const Color t3 = Color(0xFF7A7068);
  static const Color t4 = Color(0xFF4A4340);

  // Accent (cinematic amber — Oscar gold)
  static const Color accent = Color(0xFFD4991A);
  static const Color accent2 = Color(0xFFE8B830);
  static const Color accentDark = Color(0xFFA87210);
  // Use on light/white backgrounds (e.g. print callsheet) — passes WCAG AA 4.5:1
  static const Color accentOnLight = Color(0xFF9B6708);

  // Semantic
  static const Color green = Color(0xFF22D27A);
  static const Color greenDim = Color(0xFF1A9E5C);
  static const Color greenBg = Color(0xFF0D1F15);

  // Warning/caution — shifted to orange so it stays distinct from brand gold
  static const Color amber = Color(0xFFF0883A);
  static const Color amberDim = Color(0xFFC26B26);
  static const Color amberBg = Color(0xFF261509);

  static const Color red = Color(0xFFF16363);
  static const Color redDim = Color(0xFFC03030);
  static const Color redBg = Color(0xFF1F0D0D);

  static const Color teal = Color(0xFF22D3EE);
  static const Color tealDim = Color(0xFF0E9DB0);
  static const Color tealBg = Color(0xFF0A1B1F);

  // Department colors
  static const Color deptBlue = Color(0xFF5B8FFF);
  static const Color deptCyan = Color(0xFF22D3EE);
  static const Color deptAmber = Color(0xFFF5BC4E);
  static const Color deptOrange = Color(0xFFF47C3C);
  static const Color deptRed = Color(0xFFF16363);
  static const Color deptPink = Color(0xFFF472B6);
  static const Color deptPurple = Color(0xFF8B6DFF);
  static const Color deptGreen = Color(0xFF34D399);
  static const Color deptTeal = Color(0xFF14B8A6);

  // Gold (money / budget) — aligned to the brand amber family
  static const Color gold = Color(0xFFE0A92E);
  static const Color goldDim = Color(0xFFB88E20);
  static const Color goldBg = Color(0xFF1F1A08);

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
