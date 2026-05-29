import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

enum FSnackbarVariant { success, warning, error, info }

class FSnackbar {
  FSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    FSnackbarVariant variant = FSnackbarVariant.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final (color, icon) = switch (variant) {
      FSnackbarVariant.success => (AppColors.green, AppIcons.success),
      FSnackbarVariant.warning => (AppColors.amber, AppIcons.alert),
      FSnackbarVariant.error => (AppColors.red, AppIcons.error),
      FSnackbarVariant.info => (AppColors.accent, AppIcons.info),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: AppColors.bg3,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.md_,
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: AppTextStyles.body)),
          ],
        ),
      ),
    );
  }
}
