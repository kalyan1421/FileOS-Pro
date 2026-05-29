import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'f_button.dart';

class FErrorView extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback? onRetry;

  const FErrorView({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.error, size: 36, color: AppColors.red),
            const SizedBox(height: 12),
            Text(title, style: AppTextStyles.h3),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!,
                  textAlign: TextAlign.center,
                  style:
                      AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FButton(label: 'Retry', onTap: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
