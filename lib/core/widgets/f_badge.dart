import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

enum BadgeVariant { success, warning, error, info, neutral }

class FBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;
  final double? fontSize;
  final Color? customColor;

  const FBadge(
    this.label, {
    super.key,
    this.variant = BadgeVariant.neutral,
    this.fontSize,
    this.customColor,
  });

  Color get _color {
    if (customColor != null) return customColor!;
    return switch (variant) {
      BadgeVariant.success => AppColors.green,
      BadgeVariant.warning => AppColors.amber,
      BadgeVariant.error => AppColors.red,
      BadgeVariant.info => AppColors.accent,
      BadgeVariant.neutral => AppColors.t3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: AppRadius.pill_,
        border: Border.all(color: c.withValues(alpha: 0.25), width: 0.5),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: fontSize ?? 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: c,
        ),
      ),
    );
  }
}
