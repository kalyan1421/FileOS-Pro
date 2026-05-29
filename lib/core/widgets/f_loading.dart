import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class FLoading extends StatelessWidget {
  final String? message;
  final double size;

  const FLoading({super.key, this.message, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: const CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.accent),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!,
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          ],
        ],
      ),
    );
  }
}
