import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

class FCodeBadge extends StatelessWidget {
  final String code;
  const FCodeBadge(this.code, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.bg4,
        borderRadius: AppRadius.xs_,
        border: Border.all(color: AppColors.b2),
      ),
      child: Text(code, style: AppTextStyles.code),
    );
  }
}
