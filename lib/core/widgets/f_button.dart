import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

enum FButtonVariant { primary, secondary, ghost, danger }

class FButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final FButtonVariant variant;
  final bool loading;
  final bool compact;

  const FButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.variant = FButtonVariant.primary,
    this.loading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (variant) {
      FButtonVariant.primary => (
          AppColors.accent,
          Colors.white,
          AppColors.accent
        ),
      FButtonVariant.secondary => (
          AppColors.bg3,
          AppColors.t1,
          AppColors.b2
        ),
      FButtonVariant.ghost => (
          Colors.transparent,
          AppColors.accent,
          AppColors.accent.withValues(alpha: 0.3)
        ),
      FButtonVariant.danger => (
          AppColors.redBg,
          AppColors.red,
          AppColors.red.withValues(alpha: 0.3)
        ),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: AppRadius.md_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.md_,
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.5, color: fg),
                )
              else if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 6),
              ],
              Text(label, style: AppTextStyles.label.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
